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
.\scripts\install-schedule.ps1            # every day at 08:00 (runs later if the PC was off)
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
## TrendForge daily report — 2026-11-19

_759 repositories and 266 discussions analyzed from api, hackernews, reddit, search, trending-daily, trending-weekly._

### 🔥 Trending technologies

| # | Topic | Momentum | Change (7d) | Leading repos |
|---|---|---|---|---|
| 1 | **AI Agents** | 27.4k | new | [univer](https://github.com/dream-num/univer), [modern-web-guidance-src](https://github.com/GoogleChrome/modern-web-guidance-src), [superpowers](https://github.com/obra/superpowers) |
| 2 | **AI Coding Tools** | 22.5k | new | [rust-anything](https://github.com/erkamyaman/rust-anything), [modern-web-guidance-src](https://github.com/GoogleChrome/modern-web-guidance-src), [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) |
| 3 | **LLM Apps & RAG** | 19.0k | new | [dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model), [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [last30days-skill](https://github.com/mvanhorn/last30days-skill) |
| 4 | **Web & App Frameworks** | 13.6k | new | [rust-anything](https://github.com/erkamyaman/rust-anything), [superpowers](https://github.com/obra/superpowers), [astryx](https://github.com/meta/astryx) |
| 5 | **Developer Tools** | 11.9k | new | [rust-anything](https://github.com/erkamyaman/rust-anything), [dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model), [photocraft](https://github.com/storytold/photocraft) |
| 6 | **MCP Tooling** | 10.5k | new | [rust-anything](https://github.com/erkamyaman/rust-anything), [SoduWork](https://github.com/mdiri-ai/SoduWork), [ffmpeg-skill](https://github.com/kajisho5/ffmpeg-skill) |
| 7 | **Infra, Self-hosting & Security** | 9.0k | new | [Claude-BugHunter](https://github.com/elementalsouls/Claude-BugHunter), [SoduWork](https://github.com/mdiri-ai/SoduWork), [cleanyourtv](https://github.com/Gathin23/cleanyourtv) |
| 8 | **Local Inference** | 3.5k | new | [linger](https://github.com/simplexai-labs/linger), [yogurt](https://github.com/FrigadeHQ/yogurt), [inference-optimisation-skill](https://github.com/sybil-solutions/inference-optimisation-skill) |

### 🚀 Top repositories today

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [erkamyaman/rust-anything](https://github.com/erkamyaman/rust-anything) | 4.4k | +1.9k today | Rewrite your whole app in Rust, one piece at a time, checked against the original's recorded behavior at every step. CLIs, HTTP servers a… |
| [storytold/craft-anything](https://github.com/storytold/craft-anything) | 38.0k | +1.5k today | Rust project for understanding how software works and building your own. |
| [dream-num/univer](https://github.com/dream-num/univer) | 30.4k | +574 today | An open-source office SDK for spreadsheets, docs and boards that can be embedded in other products. |
| [GoogleChrome/modern-web-guidance-src](https://github.com/GoogleChrome/modern-web-guidance-src) | 9.0k | +327 today | Source for web best-practice guidance meant to be fed to coding agents. |
| [obra/superpowers](https://github.com/obra/superpowers) | 321.7k | +2.0k today | An agentic skills framework and software development methodology for coding agents. |
| [meta/astryx](https://github.com/meta/astryx) | 30.8k | +370 today | Open-source design system that can be fully customized and is built to work with agents. |
| [Ebony-Vinyl/dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model) | 80.7k | +1.2k today | dsh plugin that claims free, unlimited access to frontier models with no API key. |
| [krisgfx9/Wireless-Device-Battery-Monitor](https://github.com/krisgfx9/Wireless-Device-Battery-Monitor) | 4.4k | +818 today | A lightweight Windows tray app showing battery levels of wireless peripherals. |
| [ccch1mneyyy/dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) | 27.9k | +1.1k today | An Android client for DeepSeek Harness that runs on the phone itself or remotely controls DSH on a computer. |
| [mvanhorn/last30days-skill](https://github.com/mvanhorn/last30days-skill) | 70.5k | +952 today | An agent skill that researches a topic across Reddit, X, YouTube, HN, Polymarket and the web. |

### 🎓 For students

**Learn from these**

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [freeCodeCamp/freeCodeCamp](https://github.com/freeCodeCamp/freeCodeCamp) | 459.3k | +49 today | freeCodeCamp.org's open-source codebase and curriculum. Learn math, programming, and computer science for free. |
| [EbookFoundation/free-programming-books](https://github.com/EbookFoundation/free-programming-books) | 401.9k | +65 today | :books: Freely available programming books |
| [nilbuild/developer-roadmap](https://github.com/nilbuild/developer-roadmap) | 372.4k | +68 today | Interactive roadmaps, guides and other educational content to help developers grow in their careers. |
| [jwasham/coding-interview-university](https://github.com/jwasham/coding-interview-university) | 364.5k | +43 today | A complete computer science study plan to become a software engineer. |
| [practical-tutorials/project-based-learning](https://github.com/practical-tutorials/project-based-learning) | 290.0k | +48 today | Curated list of project-based tutorials |
| [TheAlgorithms/Python](https://github.com/TheAlgorithms/Python) | 226.3k | +41 today | All Algorithms implemented in Python |
| [getify/You-Dont-Know-JS](https://github.com/getify/You-Dont-Know-JS) | 184.9k | +5 today | A book series (2 published editions) on the JS language. |
| [krahets/hello-algo](https://github.com/krahets/hello-algo) | 132.5k | +29 today | 《Hello 算法》：动画图解、一键运行的数据结构与算法教程。支持简中、繁中、English、日本語，提供 Python, Java, C++, C, C#, JS, Go, Swift, Rust, Ruby, Kotlin, TS, Dart 等代码实现 |

**Make your first open-source contribution** (active projects with many `good first issue`s)

- [microsoft/vscode](https://github.com/microsoft/vscode/contribute) — 195.6k★ · TypeScript
- [vercel/next.js](https://github.com/vercel/next.js/contribute) — 143.6k★ · JavaScript
- [excalidraw/excalidraw](https://github.com/excalidraw/excalidraw/contribute) — 136.0k★ · TypeScript
- [ggml-org/llama.cpp](https://github.com/ggml-org/llama.cpp/contribute) — 135.7k★ · C++
- [nexu-io/open-design](https://github.com/nexu-io/open-design/contribute) — 108.4k★ · TypeScript
- [pytorch/pytorch](https://github.com/pytorch/pytorch/contribute) — 105.7k★ · Python

### 💡 Build opportunities

#### AI Agents

Skill and methodology repos for coding agents are leading the gains: obra/superpowers added 1905 stars and anthropics/skills added 773. Discussion has moved to trust and safety, with high-scoring HN threads on Windows 11 tracking which agents you use (663pts), keeping credentials away from agents (121pts) and agents choosing hackable options (76pts).

**Gaps:** No simple way to give agents scoped credentials without exposing real secrets; Third-party skills get no vetting or trust scoring before install; Nothing checks whether an agent chose an insecure dependency or pattern; Claims like 'free unlimited frontier models' are not verified for safety

- **Credential Broker for Agents** _(advanced)_ — A local proxy that injects short-lived, scoped tokens into the API calls an agent makes, so the agent never sees the raw secret. For developers who run coding agents on real repos.
- **Skill Auditor** _(intermediate 🎓)_ — A CLI that statically scans an agent skill bundle for risky shell commands, network calls and prompt-injection text before you install it. For teams adopting skills from public repos.
- **Hackable-Choice Linter** _(intermediate 🎓)_ — A pre-commit check that flags insecure libraries, weak defaults and outdated patterns that an agent added in a diff. For reviewers of agent-written code.

#### AI Coding Tools

Interest is centered on model routing, running agents from other devices and review tooling: dsh-Go (+1167), open-code-review (+764), magpie (+518). Talk is about verification (80pts) and usage limits costing 2x to 10x (76pts).

**Gaps:** No clear breakdown of why a session used so much of the usage limit; Verification steps are ad hoc and not built into the agent loop; No mobile approval flow that works across different agents; Review results are not linked back to agent prompts

- **Usage Limit Explainer** _(beginner 🎓)_ — Parses agent session logs and shows which steps used the most tokens, such as large reads or retries, with suggested fixes. For Claude Code users who hit their limits.
- **Verify Gate** _(intermediate 🎓)_ — A hook that requires tests, type checks or screenshots to pass before an agent can mark a task done. For teams that want agent work they can rely on.
- **Pocket Approver** _(intermediate 🎓)_ — A phone notification app for approving or rejecting agent permission requests from any CLI. For developers who run long agent tasks.

#### LLM Apps & RAG

Claude skills for creative and specialist work are growing quickly, including Claude-BugHunter (+1007), ffmpeg-skill (+1376), rea-video and lemo-opuscar. On r/ClaudeAI, the top posts are about creative builds and prompt injection (469pts).

**Gaps:** No shared way to judge whether the output of a creative skill is good; Prompt-injection defense for skills that read untrusted content; No easy way to discover and combine related skills; No cost visibility per skill run

- **Skill Output Eval Harness** _(intermediate 🎓)_ — Runs a skill against fixed inputs and scores the results with rubrics and screenshots. For skill authors like those behind unslop or opuscar.
- **Injection Tripwire** _(advanced)_ — A wrapper that marks untrusted text inside a skill's input and warns when the model follows instructions hidden in it. For anyone whose skills read web pages, videos or documents.
- **Skill Pipeline Composer** _(intermediate 🎓)_ — A small YAML runner that chains skills together, for example rea-video breakdown, then a film style, then ffmpeg editing. For creators building multi-step media workflows.

#### Web & App Frameworks

Frontends are adapting to agents: ag-ui added 1444 stars, and meta/astryx (+595) is a design system built to work with agents. Established frameworks such as svelte (+533) are still growing steadily.

**Gaps:** No ready-made UI components that implement ag-ui; No docs for design systems written for agents to read; No testing tools for agent-driven UIs; Little guidance on how frontend workflows change with agents

- **AG-UI Svelte Kit** _(intermediate 🎓)_ — Svelte components for ag-ui events such as streaming, tool calls and approvals. For Svelte developers adding agents to their apps.
- **Design System to Agent Spec** _(beginner 🎓)_ — Exports a component library's tokens and usage rules into a context file that agents can follow. For design teams using coding agents.
- **AG-UI Replay Tester** _(advanced)_ — Records ag-ui event streams and replays them in tests to catch UI regressions. For teams shipping agent UIs.

<!-- TRENDFORGE:END -->

## License

MIT
