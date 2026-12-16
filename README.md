# TrendForge AI

**Discover what's trending. Understand what's missing. Build what's next.**

TrendForge collects trending repositories and discussions from GitHub, Hacker News and Reddit every day,
groups them into technology topics, and (optionally) uses Claude to explain what each project solves,
why a topic is gaining momentum, what is still missing, and which tools are worth building next.

It has a dedicated **🎓 For Students** track: trending learning resources, roadmaps and interview prep,
active projects with lots of `good first issue`s for a first open-source contribution, and
portfolio-worthy project ideas.

- 🌐 **Dashboard** — [chaitanya-pallerla.github.io/trendforge](https://chaitanya-pallerla.github.io/trendforge/):
  filter by topic, audience (developers/students), language, stars, repo age, source, GitHub topic,
  "good first issues", "discussed on HN/Reddit" and more. Every filtered view has a shareable link.
- 📰 **Daily report** — [`reports/LATEST.md`](reports/LATEST.md) (plus a dated archive), and the summary below
- 🔁 **Updated daily** by GitHub Actions — free to run; no server, no database

## How it works

```
GitHub Trending ─┐
GitHub Search   ─┼─► merge & dedupe ─► score (star gains, velocity, buzz) ─► classify into topics
Hacker News     ─┤                                                              │
Reddit          ─┘   (camofox-browser fallback for blocked sites)               ▼
                                         Claude (optional): summaries, gaps, build ideas
                                                              │
                     site/data/latest.json · site/data/trends.json · reports/YYYY-MM-DD.md
```

| What | How |
|---|---|
| Star growth | `stars today/this week` from GitHub Trending, plus daily snapshots in `data/snapshots/` (committed to git, so history accumulates for free) |
| Topic momentum | Sum of trend scores of the top repos in a topic; the change is versus 7 days ago (`site/data/trends.json`) |
| Categories | Transparent keyword + GitHub-topic rules in [`trendforge/categories.py`](trendforge/categories.py) — PRs welcome |
| AI layer | Claude through **your Claude account** via the Claude Code CLI (`claude -p`, no API key), or an API key as fallback. Built to be token-efficient: tools/MCP/default system prompt disabled, repos batched ~25 per call, repo insights cached 60 days, all topics in one call. **Data updates daily; the AI step runs weekly** (`TRENDFORGE_AI_INTERVAL_DAYS`, `--ai-now` to force): ~3–4 calls, ~40–50k tokens per week. Cache lives in `data/cache/` and is reused on the days in between |

## Quick start

```bash
python -m venv .venv
# Windows: .venv\Scripts\activate    macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env                 # add GITHUB_TOKEN (recommended) and ANTHROPIC_API_KEY (optional)

python -m trendforge run             # collect + analyze + write site/data and reports/
python -m trendforge run --no-ai     # skip Claude
python -m trendforge serve           # open http://127.0.0.1:8000
pytest -q
```

### Using camofox-browser for blocked sites

Some sources (notably Reddit) block plain HTTP clients **and** datacenter IPs such as GitHub Actions
runners. TrendForge therefore runs best from a normal home connection through
[camofox-browser](https://github.com/jo-inc/camofox-browser), a real (Camoufox/Firefox) browser with a
REST API. Requests to blocked sites are made with `fetch()` *inside* a browser tab on that site, so they
carry a real browser fingerprint and cookies.

```bash
# in the camofox-browser repo
npm install && npm start           # http://localhost:9377
# in .env
CAMOFOX_URL=http://localhost:9377
```

### Automatic daily run on your PC (Windows)

[`scripts/daily.ps1`](scripts/daily.ps1) starts camofox, collects everything, stops camofox, then commits
and pushes the new data, which triggers the GitHub Pages redeploy. Schedule it once:

```powershell
.\scripts\install-schedule.ps1            # every day at 07:00 (later if the PC was off); camofox is stopped after each run and at 09:00
.\scripts\install-schedule.ps1 -At 07:30  # pick a time
Start-ScheduledTask -TaskName 'TrendForge Daily'   # run now
.\scripts\install-schedule.ps1 -Uninstall
```

The Camoufox browser (~1.3 GB), profiles and temp files go to `E:\camofox-data` by default
(`-CamofoxDataDir` or `CAMOFOX_DATA_DIR` to change). Logs are in `logs/`.

The GitHub Actions workflow is the **backup**: at 18:00 UTC it checks whether today's data was already
pushed. If not (PC was off), it collects without Reddit so the site still updates.

## Deploy your own (daily updates)

1. Push this folder to a new GitHub repository.
2. **Settings → Pages → Source: GitHub Actions.**
3. **Settings → Secrets and variables → Actions**: add `ANTHROPIC_API_KEY` (optional, enables AI analysis).
   `GITHUB_TOKEN` is provided automatically.
4. **Actions → Daily trend update → Run workflow** once. After that the backup job runs daily at
   18:00 UTC, and every push of new data (e.g. from `scripts/daily.ps1`) redeploys the dashboard.

## Contributing

Good first contributions: improve category rules, add a data source (`trendforge/sources/`), improve the
dashboard (`site/`), or add tests (`tests/`). See the roadmap below.

**Roadmap**
- [x] Phase 1 — trend aggregator: GitHub Trending + Search, HN, Reddit, history, dashboard, daily report
- [x] Phase 2 — AI layer: summaries, problem solved, audience, topic explanations
- [ ] Phase 3 — opportunity engine: mine issues/feature requests of top repos for recurring complaints
- [ ] More sources: Product Hunt, Hugging Face trending, arXiv, dev.to
- [ ] Weekly digest (RSS / email)

## Latest

<!-- TRENDFORGE:START -->
## TrendForge daily report — 2026-12-16

_769 repositories and 235 discussions analyzed from api, hackernews, reddit, search, trending-daily, trending-weekly._

### 🔥 Trending technologies

| # | Topic | Momentum | Change (7d) | Leading repos |
|---|---|---|---|---|
| 1 | **AI Agents** | 62.5k | +32% | [freefall](https://github.com/walidboulanouar/freefall), [orca](https://github.com/stablyai/orca), [sculta](https://github.com/wrong-nebula/sculta) |
| 2 | **LLM Apps & RAG** | 57.4k | +34% | [freefall](https://github.com/walidboulanouar/freefall), [orca](https://github.com/stablyai/orca), [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) |
| 3 | **MCP Tooling** | 40.2k | +91% | [freefall](https://github.com/walidboulanouar/freefall), [sculta](https://github.com/wrong-nebula/sculta), [ARTEX](https://github.com/BaaRai/ARTEX) |
| 4 | **AI Coding Tools** | 39.6k | -15% | [orca](https://github.com/stablyai/orca), [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [ponytail](https://github.com/DietrichGebert/ponytail) |
| 5 | **Developer Tools** | 31.5k | -10% | [orca](https://github.com/stablyai/orca), [sculta](https://github.com/wrong-nebula/sculta), [f-ck_data_brokers](https://github.com/gary23w/f-ck_data_brokers) |
| 6 | **Infra, Self-hosting & Security** | 27.2k | +106% | [Hentai-Park](https://github.com/twobirdsfly/Hentai-Park), [tailremote](https://github.com/LewisOrton/tailremote), [Decepticon](https://github.com/BitterSecurity/Decepticon) |
| 7 | **Web & App Frameworks** | 17.7k | +16% | [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [ARTEX](https://github.com/BaaRai/ARTEX), [rust-anything](https://github.com/erkamyaman/rust-anything) |
| 8 | **Local Inference** | 12.2k | +35% | [magnitude](https://github.com/magnitudedev/magnitude), [opensky](https://github.com/saadkamal/opensky), [LangBot](https://github.com/langbot-app/LangBot) |

### 🚀 Top repositories today

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [walidboulanouar/freefall](https://github.com/walidboulanouar/freefall) | 13.7k | +11.3k today | An open-source voice and screen agent for macOS that works with any model. |
| [stablyai/orca](https://github.com/stablyai/orca) | 187.9k | +2.9k today | A tool for running a fleet of coding agents such as Claude Code and Codex on your own subscription. |
| [ccch1mneyyy/dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) | 58.3k | +2.4k today | An Android client for DeepSeek Harness that runs on the phone itself or remotely controls DSH on a computer. |
| [wrong-nebula/sculta](https://github.com/wrong-nebula/sculta) | 29.3k | +1.8k today | A small pure-Rust headless 3D B-rep modeling engine with a CLI and MCP server, inspired by Blender. |
| [twobirdsfly/Hentai-Park](https://github.com/twobirdsfly/Hentai-Park) | 18.3k | +1.9k today | A cross-platform client that aggregates adult content. |
| [LewisOrton/tailremote](https://github.com/LewisOrton/tailremote) | 8.4k | +2.2k today | A tiny native remote desktop host for macOS, Windows and Omarchy that runs over Tailscale or LAN. |
| [BitterSecurity/Decepticon](https://github.com/BitterSecurity/Decepticon) | 17.2k | +2.6k today | An autonomous AI agent for red-team hacking. |
| [BaaRai/ARTEX](https://github.com/BaaRai/ARTEX) | 43.5k | +1.2k today | An English translation of ARTEX, an autonomous AI penetration testing system written in Go. |
| [gary23w/f-ck_data_brokers](https://github.com/gary23w/f-ck_data_brokers) | 9.8k | +1.4k today | A Python script that sends opt-out and deletion requests to data brokers for you. |
| [magnitudedev/magnitude](https://github.com/magnitudedev/magnitude) | 20.9k | +764 today | An open-source inference engine that splits models across GPU, RAM and SSD. |

### 🎓 For students

**Learn from these**

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [xiaoyang111222/cn-math-taxonomy](https://github.com/xiaoyang111222/cn-math-taxonomy) | 11.2k | +52 today | A knowledge graph for 10 Chinese K-12 subjects, with 4,068 topics, 6,429 prerequisite links and 16,419 questions. |
| [datawhalechina/hello-agents](https://github.com/datawhalechina/hello-agents) | 90.1k | +71 today | A Chinese tutorial on building AI-native agents from scratch, from theory to practice. |
| [practical-tutorials/project-based-learning](https://github.com/practical-tutorials/project-based-learning) | 291.6k | +85 today | Curated list of project-based tutorials |
| [DozenTwelve/Papermorph](https://github.com/DozenTwelve/Papermorph) | 3.2k | +28 today | An AI skill that turns books into animated, narrated, interactive web experiences |
| [EbookFoundation/free-programming-books](https://github.com/EbookFoundation/free-programming-books) | 403.9k | +44 today | A large curated list of free programming books and learning resources in many languages. |
| [nilbuild/developer-roadmap](https://github.com/nilbuild/developer-roadmap) | 373.9k | +59 today | Interactive roadmaps, guides and other educational content to help developers grow in their careers. |
| [opf/openproject](https://github.com/opf/openproject) | 18.4k | +36 today | OpenProject is the leading open source project management software for product, project and portfolio management. A powerful Jira alterna… |
| [amitshekhariitbhu/forward-deployed-engineer-roadmap](https://github.com/amitshekhariitbhu/forward-deployed-engineer-roadmap) | 1.6k | +31 today | Forward Deployed Engineer Roadmap - A step-by-step roadmap to become a Forward Deployed Engineer (FDE) in AI, with a blog for every topic. |

**Make your first open-source contribution** (active projects with many `good first issue`s)

- [ggml-org/llama.cpp](https://github.com/ggml-org/llama.cpp/contribute) — 139.4k★ · C++
- [rtk-ai/rtk](https://github.com/rtk-ai/rtk/contribute) — 90.1k★ · Rust
- [nexu-io/open-design](https://github.com/nexu-io/open-design/contribute) — 112.4k★ · TypeScript
- [OpenHands/OpenHands](https://github.com/OpenHands/OpenHands/contribute) — 95.7k★ · TypeScript
- [langgenius/dify](https://github.com/langgenius/dify/contribute) — 163.2k★ · Python
- [elastic/elasticsearch](https://github.com/elastic/elasticsearch/contribute) — 79.5k★ · Java

### 💡 Build opportunities

#### AI Agents

Running coding agents at scale (orca +3039) and agents that do specialized work (hyperframes for video, sculta for 3D, Decepticon and ARTEX for offensive security) are pulling the most new stars. Agent memory (hindsight) and context management (context-mode) are also gaining. On Hacker News, Gemini Agent drew 572 points, and a live malicious campaign targeting AI agents drew 107.

**Gaps:** Nothing in the data defends agents against attacks like the AI Hulud campaign; No shared way to measure whether agent memory actually helps across different frameworks; Fleet runners don't show cost and outcome together; Autonomous red-team agents lack audit trails and scope guardrails

- **Agent Supply-Chain Scanner** _(intermediate 🎓)_ — A CLI that checks installed agent skills, plugins and MCP servers for malicious instructions or suspicious network calls. It is for developers running Claude Code, Codex or fleets of agents.
- **Memory Bench Harness** _(intermediate 🎓)_ — A small test suite that plugs in different memory backends and scores how well an agent recalls past tasks. It is for teams deciding whether to adopt a memory layer like hindsight.
- **Red-Team Scope Guard** _(advanced)_ — A proxy that sits in front of pentest agents, enforces the allowed targets and records every action for reporting. It is for security teams trying tools like Decepticon or ARTEX.

#### LLM Apps & RAG

Agent skills and harnesses lead this category: ponytail gained 6790 stars and orca 3039, and a mobile client for DeepSeek Harness (dsh-Go) gained 2787. On r/ClaudeAI, posts about giving Claude access to personal tools reached 2066 and 732 points. An LLM Memory Calculator reached 132 points on Hacker News.

**Gaps:** Unclear safety for personal-data integrations like calendar access; No way to verify whether 'free model' plugins are legitimate or safe; Hard to know what a long agent session actually costs in tokens; Knowledge-base quality in chat bots is rarely checked

- **Personal Integration Permission Layer** _(intermediate 🎓)_ — A local broker that gives assistants limited, revocable access to calendar, email and files, with an action log. It is for people connecting Claude to their personal life.
- **Plugin Trust Checker** _(intermediate 🎓)_ — A tool that inspects LLM plugins for where they send data and what credentials they handle before you install them. It is for users of dsh and similar plugin ecosystems.
- **Session Cost Visualizer** _(beginner 🎓)_ — A tool that reads agent session logs and shows where tokens and money go, turn by turn. It is for heavy users of chat and coding agents.

#### MCP Tooling

MCP servers are becoming the default interface for specialized engines, such as sculta for 3D and worldmonitor for global intelligence data, and for recorders and skill packs. Companies are starting to ship them too: Nubank's MCP server announcement drew 88 points on Hacker News. Tools that feed agents richer context, like clipy and context-mode, are also growing.

**Gaps:** No security review process for third-party MCP servers, especially in finance; Few tools for testing MCP servers against different clients; MCP calls lack permission prompts that match how risky the action is; Hard to discover which MCP server fits a task

- **MCP Conformance Tester** _(intermediate 🎓)_ — A CLI that checks an MCP server's tool schemas and error handling and how well it works across clients. It is for MCP server authors.
- **MCP Policy Gateway** _(advanced)_ — A proxy that labels MCP tools as read or write and requires approval for risky calls such as payments. It is for users connecting agents to financial or personal services.
- **MCP Server Finder** _(beginner 🎓)_ — A searchable directory that indexes MCP servers by capability and shows their trust signals. It is for developers choosing which tools to connect.

#### AI Coding Tools

Skills that steer coding agents (ponytail +6790) and orchestrators (orca +3039) are leading. Token waste is a visible concern: one user's logs showed 97.6% of tokens went to re-reading the chat, which is the problem context-mode targets. Plugin ecosystems like cursor/plugins (+780) and self-improving agents like hermes-agent are also growing.

**Gaps:** No standard way to measure how much a skill actually changes agent output; Skills and plugins don't carry over between Claude Code, Codex and Cursor; Hard to review changes produced by a fleet of agents; Self-improving agents give little visibility into which learned skills are reliable

- **Skill A/B Tester** _(intermediate 🎓)_ — A tool that runs the same tasks with and without a skill and compares diff size, tests passed and tokens used. It is for skill authors and teams choosing skills.
- **Cross-Agent Skill Converter** _(intermediate 🎓)_ — A converter that ports skills and plugins between Claude Code, Codex and the Cursor plugin spec. It is for developers who use several agents.
- **Fleet Diff Reviewer** _(advanced)_ — A review interface that groups, ranks and summarizes pull requests from many parallel agents. It is for developers running orca-style fleets.

<!-- TRENDFORGE:END -->

## License

MIT
