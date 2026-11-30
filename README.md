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
## TrendForge daily report — 2026-11-29

_795 repositories and 222 discussions analyzed from api, hackernews, reddit, search, trending-daily, trending-weekly._

### 🔥 Trending technologies

| # | Topic | Momentum | Change (7d) | Leading repos |
|---|---|---|---|---|
| 1 | **AI Agents** | 33.4k | +1% | [ARTEX](https://github.com/BaaRai/ARTEX), [dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model), [superpowers](https://github.com/obra/superpowers) |
| 2 | **AI Coding Tools** | 33.3k | +1% | [Claude-BugHunter](https://github.com/elementalsouls/Claude-BugHunter), [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [app-store-compliance](https://github.com/mjmirza/app-store-compliance) |
| 3 | **LLM Apps & RAG** | 32.3k | -3% | [Claude-BugHunter](https://github.com/elementalsouls/Claude-BugHunter), [dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model), [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) |
| 4 | **Developer Tools** | 24.0k | +60% | [dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model), [CLI-Anything](https://github.com/HKUDS/CLI-Anything), [last30days-skill](https://github.com/mvanhorn/last30days-skill) |
| 5 | **MCP Tooling** | 20.5k | +28% | [ARTEX](https://github.com/BaaRai/ARTEX), [autoclip](https://github.com/zhouxiaoka/autoclip), [rust-anything](https://github.com/erkamyaman/rust-anything) |
| 6 | **Infra, Self-hosting & Security** | 19.1k | +25% | [Claude-BugHunter](https://github.com/elementalsouls/Claude-BugHunter), [ARTEX](https://github.com/BaaRai/ARTEX), [app-store-compliance](https://github.com/mjmirza/app-store-compliance) |
| 7 | **Web & App Frameworks** | 17.9k | +23% | [ARTEX](https://github.com/BaaRai/ARTEX), [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [superpowers](https://github.com/obra/superpowers) |
| 8 | **Local Inference** | 7.6k | -10% | [llm.asm](https://github.com/alesha-pro/llm.asm), [opensre](https://github.com/Tracer-Cloud/opensre), [linger](https://github.com/simplexai-labs/linger) |

### 🚀 Top repositories today

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [elementalsouls/Claude-BugHunter](https://github.com/elementalsouls/Claude-BugHunter) | 28.0k | +1.2k today | A Claude Code skill bundle for bug bounty and red-team work, with 82 skills and 681 disclosed-report patterns. |
| [trustno1-coder/VIctory-NVIDIA](https://github.com/trustno1-coder/VIctory-NVIDIA) | 8.2k | +2.8k today | VIctory (Xbox Series compatibility layer) tuned for NVIDIA RTX cards: Series X at 2560x1440 with DLSS, about 26-30 fps on an RTX 5070, DL… |
| [BaaRai/ARTEX](https://github.com/BaaRai/ARTEX) | 25.2k | +1.1k today | An English translation of ARTEX, an autonomous AI penetration testing system written in Go. |
| [Ebony-Vinyl/dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model) | 90.4k | +680 today | dsh plugin that claims free, unlimited access to frontier models with no API key. |
| [storytold/craft-anything](https://github.com/storytold/craft-anything) | 45.5k | +457 today | Rust project for understanding how software works and building your own. |
| [ccch1mneyyy/dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) | 34.4k | +657 today | An Android client for DeepSeek Harness that runs on the phone itself or remotely controls DSH on a computer. |
| [obra/superpowers](https://github.com/obra/superpowers) | 329.5k | +825 today | An agentic skills framework and software development methodology for coding agents. |
| [firecrawl/firecrawl](https://github.com/firecrawl/firecrawl) | 212.7k | +657 today | An API for searching, scraping and accessing 550+ data providers for AI agents. |
| [XiaoYouChR/Ghost-Downloader-3](https://github.com/XiaoYouChR/Ghost-Downloader-3) | 20.9k | +609 today | A cross-platform async download manager with BitTorrent support. |
| [mjmirza/app-store-compliance](https://github.com/mjmirza/app-store-compliance) | 9.0k | +717 today | A playbook and pre-submission check covering 124 documented App Store and Google Play rejection patterns. |

### 🎓 For students

**Learn from these**

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [career-ops-hq/career-ops](https://github.com/career-ops-hq/career-ops) | 85.5k | +140 today | An open-source AI job search agent that runs locally in AI CLIs. |
| [perixtar/Tech-OA-Interview-Questions](https://github.com/perixtar/Tech-OA-Interview-Questions) | 7.3k | +144 today | Daily updated list of Tech Company OAs and Interview Problems. Save your time from finding them all over the internet. |
| [openvinotoolkit/openvino](https://github.com/openvinotoolkit/openvino) | 13.1k | +100 today | OpenVINO™ is an open source toolkit for optimizing and deploying AI inference |
| [datawhalechina/hello-agents](https://github.com/datawhalechina/hello-agents) | 88.2k | +49 today | 📚 《从零开始构建智能体》——从零开始的智能体原理与实践教程 |
| [xiaoyang111222/cn-math-taxonomy](https://github.com/xiaoyang111222/cn-math-taxonomy) | 9.5k | +93 today | A knowledge graph for 10 Chinese K-12 subjects, with 4,068 topics, 6,429 prerequisite links and 16,419 questions. |
| [nilbuild/developer-roadmap](https://github.com/nilbuild/developer-roadmap) | 373.0k | +85 today | Interactive roadmaps, guides and other educational content to help developers grow in their careers. |
| [practical-tutorials/project-based-learning](https://github.com/practical-tutorials/project-based-learning) | 290.7k | +47 today | Curated list of project-based tutorials |
| [jwasham/coding-interview-university](https://github.com/jwasham/coding-interview-university) | 365.2k | +41 today | A complete computer science study plan to become a software engineer. |

**Make your first open-source contribution** (active projects with many `good first issue`s)

- [Gathin23/cleanyourtv](https://github.com/Gathin23/cleanyourtv/contribute) — 61.8k★ · Python
- [nexu-io/open-design](https://github.com/nexu-io/open-design/contribute) — 110.1k★ · TypeScript
- [rtk-ai/rtk](https://github.com/rtk-ai/rtk/contribute) — 88.2k★ · Rust
- [ggml-org/llama.cpp](https://github.com/ggml-org/llama.cpp/contribute) — 136.6k★ · C++
- [OpenHands/OpenHands](https://github.com/OpenHands/OpenHands/contribute) — 94.5k★ · TypeScript
- [vllm-project/vllm](https://github.com/vllm-project/vllm/contribute) — 97.8k★ · Python

### 💡 Build opportunities

#### AI Agents

Skill frameworks and orchestration are gaining the most stars: obra/superpowers added +1006, ARTEX +1525, and SoduWork +543 for running many agents together. On HN, 'LLM agents work for their parent companies, not for you' (155pts) shows people are worried about trust, and local agents like linger are getting attention.

**Gaps:** No neutral way to audit whose interests an agent is acting in; Hard to debug agents that work on localhost but fail on the server; Little guidance on when coordinating multiple agents beats a single agent; Skill quality and safety are not checked before installing

- **Agent Loyalty Auditor** _(intermediate 🎓)_ — A local proxy that logs agent actions and flags steering toward vendor products or outbound data sharing. Useful for developers who run third-party agents.
- **Skill Linter** _(beginner 🎓)_ — A CLI that scans agent skills for risky commands, vague prompts and missing tests before you install them. Built for users of superpowers-style skill ecosystems.
- **Env Diff for Agents** _(intermediate 🎓)_ — A tool that compares the localhost and server environments a browser agent runs in, covering things like headless flags, fonts and network. Built for developers deploying browser agents.

#### AI Coding Tools

Rust-migration skills are rising (fast-anything +681, rust-anything +561), as are security skills (Claude-BugHunter +1833). Claude Ship code review (288pts) and agents testing apps on emulators show agents moving into review and QA.

**Gaps:** Checking that migrated code still behaves the same in production; Cheap device testing for mobile QA agents; Knowing what agent-made pull requests cost; Fair benchmarks for agent-written fixes

- **Migration Regression Recorder** _(advanced)_ — A tool that records real traffic and replays it against code ported to Rust to catch changes in behavior. Built for teams using fast-anything or rust-anything.
- **Emulator Farm Action** _(intermediate 🎓)_ — A reusable GitHub Action that starts parallel emulators for agent beta tests. Built for indie mobile developers.
- **PR Cost Ledger** _(beginner 🎓)_ — A tool that tracks tokens, time and review outcome for each agent-made pull request. Built for teams adopting Claude Ship-style review.

#### LLM Apps & RAG

Creative and domain-specific skill bundles lead this category: Claude-BugHunter +1833, unslop +508, rea-video +400 and lemo-opuscar +384. r/ClaudeAI posts about weak default web search (613pts) and non-developers building apps (457pts) show demand for practical fixes.

**Gaps:** Better default web search for chat assistants; Beginner-safe workflows for non-developers; No way to measure whether a skill actually improves output; Unclear legitimacy of 'free unlimited model' plugins

- **Search Booster Kit** _(beginner 🎓)_ — A one-command setup that gives Claude better search sources and checks citations. Built for everyday chat users.
- **Skill A/B Bench** _(intermediate 🎓)_ — A harness that runs the same prompt with and without a skill and compares the outputs. Built for skill authors such as those behind unslop and lemo-opuscar.
- **Model Access Checker** _(intermediate)_ — A tool that checks what a model-access plugin actually calls and whether it follows the provider's terms. Built for users who are tempted by free-access claims.

#### Developer Tools

Tools that make software usable by agents are leading: CLI-Anything +1075, MROffice +929 and chrome-devtools-mcp. Codebase-understanding plugins such as floorplan and elephant-goldfish-model are also growing.

**Gaps:** No compatibility testing for agent-facing CLIs; Codebase maps go out of date; Deploy hooks are confusing on shared hosting; Hard to compare agent tool surfaces

- **CLI Contract Tester** _(intermediate 🎓)_ — A tool that checks wrapped CLIs for stable output and clear errors that agents can parse. Built for CLI-Anything contributors.
- **Living Floorplan CI** _(beginner 🎓)_ — A CI step that regenerates the codebase map on each pull request and shows what changed. Built for teams using floorplan-style maps.
- **Post-Deploy Hook Helper** _(beginner 🎓)_ — Simple templates for running build steps after a Git deploy on panels like DirectAdmin. Built for webdev beginners.

<!-- TRENDFORGE:END -->

## License

MIT
