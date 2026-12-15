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
## TrendForge daily report — 2026-12-15

_766 repositories and 223 discussions analyzed from api, hackernews, reddit, search, trending-daily, trending-weekly._

### 🔥 Trending technologies

| # | Topic | Momentum | Change (7d) | Leading repos |
|---|---|---|---|---|
| 1 | **AI Agents** | 52.8k | +12% | [orca](https://github.com/stablyai/orca), [sculta](https://github.com/wrong-nebula/sculta), [ARTEX](https://github.com/BaaRai/ARTEX) |
| 2 | **LLM Apps & RAG** | 44.4k | +3% | [orca](https://github.com/stablyai/orca), [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [Decepticon](https://github.com/BitterSecurity/Decepticon) |
| 3 | **AI Coding Tools** | 42.9k | -8% | [orca](https://github.com/stablyai/orca), [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [hyperframes](https://github.com/heygen-com/hyperframes) |
| 4 | **Developer Tools** | 33.3k | -5% | [orca](https://github.com/stablyai/orca), [sculta](https://github.com/wrong-nebula/sculta), [f-ck_data_brokers](https://github.com/gary23w/f-ck_data_brokers) |
| 5 | **MCP Tooling** | 28.3k | +34% | [sculta](https://github.com/wrong-nebula/sculta), [ARTEX](https://github.com/BaaRai/ARTEX), [hyperframes](https://github.com/heygen-com/hyperframes) |
| 6 | **Infra, Self-hosting & Security** | 23.2k | +76% | [tailremote](https://github.com/LewisOrton/tailremote), [ARTEX](https://github.com/BaaRai/ARTEX), [Decepticon](https://github.com/BitterSecurity/Decepticon) |
| 7 | **Web & App Frameworks** | 17.2k | +13% | [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [ARTEX](https://github.com/BaaRai/ARTEX), [clipy](https://github.com/clipy-recorder/clipy) |
| 8 | **Local Inference** | 15.0k | +66% | [Strata](https://github.com/Niko1221/Strata), [magnitude](https://github.com/magnitudedev/magnitude), [LangBot](https://github.com/langbot-app/LangBot) |

### 🚀 Top repositories today

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [stablyai/orca](https://github.com/stablyai/orca) | 185.0k | +3.0k today | A tool for running a fleet of coding agents such as Claude Code and Codex on your own subscription. |
| [ccch1mneyyy/dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) | 55.9k | +2.8k today | An Android client for DeepSeek Harness that runs on the phone itself or remotely controls DSH on a computer. |
| [wrong-nebula/sculta](https://github.com/wrong-nebula/sculta) | 27.5k | +2.2k today | A small pure-Rust headless 3D B-rep modeling engine with a CLI and MCP server, inspired by Blender. |
| [LewisOrton/tailremote](https://github.com/LewisOrton/tailremote) | 6.2k | +2.6k today | A tiny native remote desktop host for macOS, Windows and Omarchy that runs over Tailscale or LAN. |
| [rokartur/rscode](https://github.com/rokartur/rscode) | 10.1k | +3.4k today | VS Code 1.150.0 rebuilt as a native Rust app on GPUI, and it still runs the regular extensions. |
| [BaaRai/ARTEX](https://github.com/BaaRai/ARTEX) | 42.3k | +1.3k today | An English translation of ARTEX, an autonomous AI penetration testing system written in Go. |
| [heygen-com/hyperframes](https://github.com/heygen-com/hyperframes) | 105.9k | +3.2k today | An open-source AI video editor from HeyGen. You write HTML and it renders MP4, using Claude Code, Codex or a Studio app. |
| [Niko1221/Strata](https://github.com/Niko1221/Strata) | 64.0k | +825 today | An inference engine with one-click install for running big AI models on consumer hardware. |
| [magnitudedev/magnitude](https://github.com/magnitudedev/magnitude) | 20.1k | +786 today | An open-source inference engine that splits models across GPU, RAM and SSD. |
| [BitterSecurity/Decepticon](https://github.com/BitterSecurity/Decepticon) | 14.8k | +1.7k today | An autonomous AI agent for red-team hacking. |

### 🎓 For students

**Learn from these**

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [career-ops-hq/career-ops](https://github.com/career-ops-hq/career-ops) | 88.7k | +297 today | An open-source AI job search agent that runs locally in AI CLIs. |
| [xiaoyang111222/cn-math-taxonomy](https://github.com/xiaoyang111222/cn-math-taxonomy) | 11.1k | +73 today | A knowledge graph for 10 Chinese K-12 subjects, with 4,068 topics, 6,429 prerequisite links and 16,419 questions. |
| [datawhalechina/hello-agents](https://github.com/datawhalechina/hello-agents) | 90.0k | +69 today | A Chinese tutorial on building AI-native agents from scratch, from theory to practice. |
| [practical-tutorials/project-based-learning](https://github.com/practical-tutorials/project-based-learning) | 291.6k | +42 today | Curated list of project-based tutorials |
| [EbookFoundation/free-programming-books](https://github.com/EbookFoundation/free-programming-books) | 403.8k | +46 today | A large curated list of free programming books and learning resources in many languages. |
| [DozenTwelve/Papermorph](https://github.com/DozenTwelve/Papermorph) | 3.2k | +24 today | An AI skill that turns books into animated, narrated, interactive web experiences |
| [nilbuild/developer-roadmap](https://github.com/nilbuild/developer-roadmap) | 373.9k | +43 today | Interactive roadmaps, guides and other educational content to help developers grow in their careers. |
| [rasbt/LLMs-from-scratch](https://github.com/rasbt/LLMs-from-scratch) | 110.0k | +55 today | Implement a ChatGPT-like LLM in PyTorch from scratch, step by step |

**Make your first open-source contribution** (active projects with many `good first issue`s)

- [ggml-org/llama.cpp](https://github.com/ggml-org/llama.cpp/contribute) — 139.3k★ · C++
- [rtk-ai/rtk](https://github.com/rtk-ai/rtk/contribute) — 89.9k★ · Rust
- [nexu-io/open-design](https://github.com/nexu-io/open-design/contribute) — 112.3k★ · TypeScript
- [elastic/elasticsearch](https://github.com/elastic/elasticsearch/contribute) — 79.5k★ · Java
- [langgenius/dify](https://github.com/langgenius/dify/contribute) — 163.1k★ · Python
- [OpenHands/OpenHands](https://github.com/OpenHands/OpenHands/contribute) — 95.6k★ · TypeScript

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

#### AI Coding Tools

Skills that steer coding agents (ponytail +6790) and orchestrators (orca +3039) are leading. Token waste is a visible concern: one user's logs showed 97.6% of tokens went to re-reading the chat, which is the problem context-mode targets. Plugin ecosystems like cursor/plugins (+780) and self-improving agents like hermes-agent are also growing.

**Gaps:** No standard way to measure how much a skill actually changes agent output; Skills and plugins don't carry over between Claude Code, Codex and Cursor; Hard to review changes produced by a fleet of agents; Self-improving agents give little visibility into which learned skills are reliable

- **Skill A/B Tester** _(intermediate 🎓)_ — A tool that runs the same tasks with and without a skill and compares diff size, tests passed and tokens used. It is for skill authors and teams choosing skills.
- **Cross-Agent Skill Converter** _(intermediate 🎓)_ — A converter that ports skills and plugins between Claude Code, Codex and the Cursor plugin spec. It is for developers who use several agents.
- **Fleet Diff Reviewer** _(advanced)_ — A review interface that groups, ranks and summarizes pull requests from many parallel agents. It is for developers running orca-style fleets.

#### Developer Tools

Agent skills and harnesses dominate the developer tools list. Privacy utilities like f-ck_data_brokers (+1601) and Rust tools (sculta, photocraft, rust-anything) are also gaining. A Hacker News post about Google's Antigravity CLI writing 287 GB of logs drew 532 points.

**Gaps:** Nothing guards against runaway disk or resource use by agent CLIs; No way to confirm data-broker opt-outs actually worked; Incremental Rust migrations lack progress dashboards; Hard to find and compare which skills are worth using

- **Agent Resource Watchdog** _(beginner 🎓)_ — A lightweight daemon that caps the disk, CPU and network an agent CLI can use and kills it when it goes out of bounds. It is for developers running agents unattended.
- **Opt-Out Verifier** _(intermediate 🎓)_ — A companion tool that rechecks data broker sites on a schedule and reports which deletions actually happened. It is for users of f-ck_data_brokers.
- **Migration Parity Dashboard** _(intermediate 🎓)_ — A dashboard that tracks which modules have been ported in a rust-anything migration and whether their behavior matches the original. It is for teams migrating apps step by step.

<!-- TRENDFORGE:END -->

## License

MIT
