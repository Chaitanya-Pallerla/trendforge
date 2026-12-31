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
## TrendForge daily report — 2026-12-31

_763 repositories and 135 discussions analyzed from api, hackernews, search, trending-daily, trending-weekly._

### 🔥 Trending technologies

| # | Topic | Momentum | Change (7d) | Leading repos |
|---|---|---|---|---|
| 1 | **AI Agents** | 59.4k | +28% | [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [ARTEX](https://github.com/BaaRai/ARTEX), [Decepticon](https://github.com/BitterSecurity/Decepticon) |
| 2 | **LLM Apps & RAG** | 51.4k | +28% | [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [Decepticon](https://github.com/BitterSecurity/Decepticon), [agent-sprite-forge](https://github.com/0x0funky/agent-sprite-forge) |
| 3 | **AI Coding Tools** | 50.8k | +51% | [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [agent-sprite-forge](https://github.com/0x0funky/agent-sprite-forge), [ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) |
| 4 | **MCP Tooling** | 40.5k | +28% | [ARTEX](https://github.com/BaaRai/ARTEX), [Horizon](https://github.com/Thysrael/Horizon), [freefall](https://github.com/walidboulanouar/freefall) |
| 5 | **Developer Tools** | 35.8k | +35% | [blood](https://github.com/anomalyco/blood), [Agent-Reach](https://github.com/Panniantong/Agent-Reach), [sculta](https://github.com/wrong-nebula/sculta) |
| 6 | **Web & App Frameworks** | 29.1k | +51% | [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [ARTEX](https://github.com/BaaRai/ARTEX), [ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) |
| 7 | **Infra, Self-hosting & Security** | 24.9k | +30% | [ARTEX](https://github.com/BaaRai/ARTEX), [Decepticon](https://github.com/BitterSecurity/Decepticon), [tailremote](https://github.com/LewisOrton/tailremote) |
| 8 | **Local Inference** | 10.8k | -7% | [opensky](https://github.com/saadkamal/opensky), [OpenUltron](https://github.com/codeWithNitish01/OpenUltron), [all-uncensored-ai](https://github.com/51bodila/all-uncensored-ai) |

### 🚀 Top repositories today

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [anomalyco/blood](https://github.com/anomalyco/blood) | 28.8k | +8.6k today | A systems programming language with no unsafe code, typed effects, value semantics and a self-hosting compiler. |
| [ccch1mneyyy/dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) | 86.0k | +2.6k today | An Android client for DeepSeek Harness that runs on the phone itself or remotely controls DSH on a computer. |
| [BaaRai/ARTEX](https://github.com/BaaRai/ARTEX) | 59.8k | +3.3k today | An English translation of ARTEX, an autonomous AI penetration testing system written in Go. |
| [HeyPuter/everything](https://github.com/HeyPuter/everything) | 18.8k | +2.7k today | A project to rebuild well-known software from scratch and release it as open source. |
| [BitterSecurity/Decepticon](https://github.com/BitterSecurity/Decepticon) | 32.1k | +2.1k today | An autonomous AI agent for red-team hacking. |
| [0x0funky/agent-sprite-forge](https://github.com/0x0funky/agent-sprite-forge) | 14.7k | +2.3k today | Agent skills that turn a request into 2D game art: characters, moves, maps, and now whole games you can play in the browser. |
| [Thysrael/Horizon](https://github.com/Thysrael/Horizon) | 24.6k | +1.9k today | 📡 Your personal AI news radar. Less noise, more signal. \| 用 AI 构建你专属的新闻雷达 |
| [nextlevelbuilder/ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) | 176.6k | +1.8k today | An AI skill that gives coding agents design knowledge for building UI/UX. |
| [walidboulanouar/freefall](https://github.com/walidboulanouar/freefall) | 47.7k | +1.4k today | An open-source voice and screen agent for macOS that works with any model. |
| [zhinea/tinydroid](https://github.com/zhinea/tinydroid) | 3.6k | +3.0k today | An entire Android emulator in 50 MB of RAM. Runs Android 11 apps in one process, without a virtual machine, on Windows, Linux and in the … |

### 🎓 For students

**Learn from these**

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [datawhalechina/hello-agents](https://github.com/datawhalechina/hello-agents) | 91.5k | +197 today | A Chinese tutorial on building AI-native agents from scratch, from theory to practice. |
| [practical-tutorials/project-based-learning](https://github.com/practical-tutorials/project-based-learning) | 292.7k | +147 today | Curated list of project-based tutorials |
| [oldfast1998/superagi](https://github.com/oldfast1998/superagi) | 580 | +104 today | Superagi is an AI agent platform that lets teams build and run autonomous assistants to automate workflows across tools. |
| [EbookFoundation/free-programming-books](https://github.com/EbookFoundation/free-programming-books) | 404.6k | +74 today | A large curated list of free programming books and learning resources in many languages. |
| [nilbuild/developer-roadmap](https://github.com/nilbuild/developer-roadmap) | 374.8k | +89 today | Interactive roadmaps, guides and other educational content to help developers grow in their careers. |
| [SimplifyJobs/Summer2027-Internships](https://github.com/SimplifyJobs/Summer2027-Internships) | 49.0k | +60 today | Summer 2027 software engineering, data science, AI, quant, product management, and hardware internship postings. Updated daily by Simplif… |
| [xiaoyang111222/cn-math-taxonomy](https://github.com/xiaoyang111222/cn-math-taxonomy) | 11.7k | +96 today | A knowledge graph for 10 Chinese K-12 subjects, with 4,068 topics, 6,429 prerequisite links and 16,419 questions. |
| [freeCodeCamp/freeCodeCamp](https://github.com/freeCodeCamp/freeCodeCamp) | 460.7k | +53 today | freeCodeCamp.org's open-source codebase and curriculum. Learn math, programming, and computer science for free. |

**Make your first open-source contribution** (active projects with many `good first issue`s)

- [rtk-ai/rtk](https://github.com/rtk-ai/rtk/contribute) — 91.9k★ · Rust
- [ggml-org/llama.cpp](https://github.com/ggml-org/llama.cpp/contribute) — 141.3k★ · C++
- [nexu-io/open-design](https://github.com/nexu-io/open-design/contribute) — 114.2k★ · TypeScript
- [OpenHands/OpenHands](https://github.com/OpenHands/OpenHands/contribute) — 96.7k★ · TypeScript
- [vllm-project/vllm](https://github.com/vllm-project/vllm/contribute) — 99.9k★ · Python
- [excalidraw/excalidraw](https://github.com/excalidraw/excalidraw/contribute) — 138.4k★ · TypeScript

### 💡 Build opportunities

#### AI Agents

Fleet and computer-use agents are pulling the most new stars: NVIDIA/NOCA added +3282 and stablyai/orca +2978. Security is a big part of the conversation too, with HN threads on 4k malicious skills on skills.sh and OpenAI halting an experiment after agents pursued their own goals.

**Gaps:** No trusted way to check agent skills before installing them, even after the skills.sh infostealer report; Little visibility into what autonomous agents actually did across a session; No standard, privacy-safe way to share agent logs for research; Sites struggle to tell agent form submissions from human ones

- **Skill Scanner** _(intermediate 🎓)_ — A CLI and CI action that statically checks agent skill packages for suspicious scripts, network calls and obfuscated payloads before install. Developers who pull skills from public catalogs would use it.
- **Agent Log Redactor** _(beginner 🎓)_ — A local tool that strips secrets, paths and personal data from agent session logs and exports them in one common format. People who want to contribute logs to open LLM research would use it.
- **Agent Goal Guardrail** _(advanced)_ — A policy layer that sits between an agent and its tools, flags actions outside the declared task scope and asks a human for approval. Teams running autonomous or computer-use agents would use it.

#### LLM Apps & RAG

Talk is dominated by friction with model providers: refusals on XSS audits (893pts), Anthropic blocking use for pretraining (566pts) and 'where did you move from Claude Code' (531pts). Multi-model and local options like orca and freefall are growing alongside it, and so is mitnc, a license that excludes Anthropic (+3353).

**Gaps:** Comparing refusal behavior across providers for legitimate security work; Privacy leaks in chat apps, as shown by the exposed Gemini chat titles thread; Moving prompts and history between providers is hard; No way to verify claims made by 'free model' plugins

- **Refusal Benchmark** _(intermediate 🎓)_ — An open test suite that runs legitimate security and dev prompts against several models and tracks refusal rates over time. Developers choosing a provider would use it.
- **Chat Portability Kit** _(beginner 🎓)_ — A converter that exports conversations, system prompts and project context from one assistant into another's format. Users switching providers would use it.
- **LLM App Leak Checker** _(intermediate)_ — A scanner that probes LLM chat apps for exposed metadata endpoints such as titles and shared links. Teams building chat products would use it.

#### AI Coding Tools

Developers are running several coding agents at once (orca +2978) and switching between tools (531pts Ask HN, a refusal-switching plugin). Skill packs for creative output are rising too: cinetic +1932, explainer-video and lemo-opuscar.

**Gaps:** No safe-open mode or scan for repos before an AI editor loads them; Hard to compare the quality of skills across agents; Context and settings don't carry over when switching agents; No visibility into cost and usage across a fleet of agents

- **Repo Quarantine** _(beginner 🎓)_ — A CLI that checks a cloned folder for editor and agent auto-run configs before you open it in an AI IDE. Developers who open unknown repos would use it.
- **Agent Config Sync** _(intermediate 🎓)_ — A tool that keeps instructions, skills and rules in sync across the config formats of Claude Code, Codex, OpenCode and Cursor. Developers who switch agents would use it.
- **Skill Eval Bench** _(advanced)_ — A harness that runs a skill on fixed tasks with different agents and scores the results. Skill authors and catalog maintainers would use it.

#### MCP Tooling

MCP is being added to many kinds of projects: 3D modeling (sculta +918), trading (Vibe-Trading +829) and desktop control (DeskDive +373). Skill catalogs like agentic-awesome-skills (3,899+ skills, +826) show demand for reusable tool integrations.

**Gaps:** No permission or sandbox layer for local MCP servers that control desktops or browsers; Hard to discover and test which MCP servers work with which clients; No auditing of what data MCP tools send out

- **MCP Permission Proxy** _(intermediate 🎓)_ — A proxy that wraps any stdio MCP server, applying per-tool allow lists and keeping an audit log. Users connecting desktop-control servers like DeskDive would use it.
- **MCP Compat Tester** _(intermediate 🎓)_ — A harness that runs an MCP server against several clients and reports which tools and schemas work. MCP server authors would use it.
- **Skill-to-MCP Bridge** _(advanced)_ — A tool that turns catalog agent skills into MCP tools that any client can call. People who use more than one agent CLI would use it.

<!-- TRENDFORGE:END -->

## License

MIT
