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
## TrendForge daily report — 2026-11-17

_765 repositories and 243 discussions analyzed from api, hackernews, reddit, search, trending-daily, trending-weekly._

### 🔥 Trending technologies

| # | Topic | Momentum | Change (7d) | Leading repos |
|---|---|---|---|---|
| 1 | **AI Agents** | 41.3k | new | [dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model), [astryx](https://github.com/meta/astryx), [skills](https://github.com/anthropics/skills) |
| 2 | **LLM Apps & RAG** | 34.8k | new | [dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model), [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [ffmpeg-skill](https://github.com/kajisho5/ffmpeg-skill) |
| 3 | **AI Coding Tools** | 34.6k | new | [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [modern-web-guidance-src](https://github.com/GoogleChrome/modern-web-guidance-src), [ffmpeg-skill](https://github.com/kajisho5/ffmpeg-skill) |
| 4 | **Developer Tools** | 22.5k | new | [dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model), [GestaltX](https://github.com/huamidev/GestaltX), [elephant-goldfish-model](https://github.com/google/elephant-goldfish-model) |
| 5 | **Web & App Frameworks** | 19.9k | new | [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [astryx](https://github.com/meta/astryx), [superpowers](https://github.com/obra/superpowers) |
| 6 | **Infra, Self-hosting & Security** | 14.5k | new | [cleanyourtv](https://github.com/Gathin23/cleanyourtv), [kiri](https://github.com/libracoder/kiri), [OpenMausBot](https://github.com/milind-soni/OpenMausBot) |
| 7 | **MCP Tooling** | 12.4k | new | [ffmpeg-skill](https://github.com/kajisho5/ffmpeg-skill), [chrome-devtools-mcp](https://github.com/ChromeDevTools/chrome-devtools-mcp), [solidcraft](https://github.com/tangency-labs/solidcraft) |
| 8 | **ML & Research Code** | 5.2k | new | [paper-orchestra](https://github.com/google-research/paper-orchestra), [SkillEvaluator](https://github.com/NVIDIA/SkillEvaluator), [ANR](https://github.com/apex-compute/ANR) |

### 🚀 Top repositories today

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [Ebony-Vinyl/dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model) | 78.2k | +1.3k today | dsh plugin that claims free, unlimited access to frontier models with no API key. |
| [storytold/craft-anything](https://github.com/storytold/craft-anything) | 35.4k | +934 today | Rust project for understanding how software works and building your own. |
| [ccch1mneyyy/dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) | 25.7k | +1.2k today | An Android client for DeepSeek Harness that runs on the phone itself or remotely controls DSH on a computer. |
| [meta/astryx](https://github.com/meta/astryx) | 29.9k | +595 today | Open-source design system that can be fully customized and is built to work with agents. |
| [anefzaoui/misterdownloadmanager](https://github.com/anefzaoui/misterdownloadmanager) | 11.7k | +724 today | A cross-platform download manager written in Rust with an egui interface. |
| [anthropics/skills](https://github.com/anthropics/skills) | 196.5k | +773 today | Anthropic's public repository of Agent Skills for Claude. |
| [GoogleChrome/modern-web-guidance-src](https://github.com/GoogleChrome/modern-web-guidance-src) | 8.3k | +501 today | Source for web best-practice guidance meant to be fed to coding agents. |
| [kajisho5/ffmpeg-skill](https://github.com/kajisho5/ffmpeg-skill) | 7.6k | +1.4k today | A local video-editing toolkit for coding agents: 42 FFmpeg tools with an MCP server. |
| [Gathin23/cleanyourtv](https://github.com/Gathin23/cleanyourtv) | 58.8k | +346 today | Tool that removes bloatware from Android or Google TV over Wi-Fi and adds an Apple TV-style home screen. |
| [heydamir/unslop](https://github.com/heydamir/unslop) | 17.5k | +469 today | A Claude skill that redesigns generic, AI-looking UI into a more polished interface. |

### 🎓 For students

**Learn from these**

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [career-ops-hq/career-ops](https://github.com/career-ops-hq/career-ops) | 83.2k | +259 today | An open-source AI job search agent that runs locally in AI CLIs. |
| [xiaoyang111222/cn-math-taxonomy](https://github.com/xiaoyang111222/cn-math-taxonomy) | 8.4k | +150 today | 数学（小学到高中）、英语（三年级到高中）、初中物理的知识图谱：1644 个知识点、2403 条先修边、6723 道题，对齐课标，附自适应前置诊断。 |
| [reacher-z/Awesome-REA](https://github.com/reacher-z/Awesome-REA) | 3.0k | +65 today | Curated tools, case studies and papers for reverse engineering websites, games, apps, binaries, firmware and protocols. Source-reviewed, … |
| [datawhalechina/hello-agents](https://github.com/datawhalechina/hello-agents) | 87.2k | +81 today | 📚 《从零开始构建智能体》——从零开始的智能体原理与实践教程 |
| [luongnv89/claude-howto](https://github.com/luongnv89/claude-howto) | 47.4k | +62 today | A visual, example-driven guide to Claude Code — from basic concepts to advanced agents, with copy-paste templates that bring immediate va… |
| [nilbuild/developer-roadmap](https://github.com/nilbuild/developer-roadmap) | 372.2k | +81 today | Interactive roadmaps, guides and other educational content to help developers grow in their careers. |
| [practical-tutorials/project-based-learning](https://github.com/practical-tutorials/project-based-learning) | 289.9k | +83 today | Curated list of project-based tutorials |
| [freeCodeCamp/freeCodeCamp](https://github.com/freeCodeCamp/freeCodeCamp) | 459.2k | +49 today | freeCodeCamp.org's open-source codebase and curriculum. Learn math, programming, and computer science for free. |

**Make your first open-source contribution** (active projects with many `good first issue`s)

- [ggml-org/llama.cpp](https://github.com/ggml-org/llama.cpp/contribute) — 135.5k★ · C++
- [nexu-io/open-design](https://github.com/nexu-io/open-design/contribute) — 108.0k★ · TypeScript
- [rtk-ai/rtk](https://github.com/rtk-ai/rtk/contribute) — 86.9k★ · Rust
- [OpenHands/OpenHands](https://github.com/OpenHands/OpenHands/contribute) — 93.6k★ · TypeScript
- [vllm-project/vllm](https://github.com/vllm-project/vllm/contribute) — 97.1k★ · Python
- [excalidraw/excalidraw](https://github.com/excalidraw/excalidraw/contribute) — 135.9k★ · TypeScript

### 💡 Build opportunities

#### AI Agents

Skill and methodology repos for coding agents are leading the gains: obra/superpowers added 1905 stars and anthropics/skills added 773. Discussion has moved to trust and safety, with high-scoring HN threads on Windows 11 tracking which agents you use (663pts), keeping credentials away from agents (121pts) and agents choosing hackable options (76pts).

**Gaps:** No simple way to give agents scoped credentials without exposing real secrets; Third-party skills get no vetting or trust scoring before install; Nothing checks whether an agent chose an insecure dependency or pattern; Claims like 'free unlimited frontier models' are not verified for safety

- **Credential Broker for Agents** _(advanced)_ — A local proxy that injects short-lived, scoped tokens into the API calls an agent makes, so the agent never sees the raw secret. For developers who run coding agents on real repos.
- **Skill Auditor** _(intermediate 🎓)_ — A CLI that statically scans an agent skill bundle for risky shell commands, network calls and prompt-injection text before you install it. For teams adopting skills from public repos.
- **Hackable-Choice Linter** _(intermediate 🎓)_ — A pre-commit check that flags insecure libraries, weak defaults and outdated patterns that an agent added in a diff. For reviewers of agent-written code.

#### LLM Apps & RAG

Claude skills for creative and specialist work are growing quickly, including Claude-BugHunter (+1007), ffmpeg-skill (+1376), rea-video and lemo-opuscar. On r/ClaudeAI, the top posts are about creative builds and prompt injection (469pts).

**Gaps:** No shared way to judge whether the output of a creative skill is good; Prompt-injection defense for skills that read untrusted content; No easy way to discover and combine related skills; No cost visibility per skill run

- **Skill Output Eval Harness** _(intermediate 🎓)_ — Runs a skill against fixed inputs and scores the results with rubrics and screenshots. For skill authors like those behind unslop or opuscar.
- **Injection Tripwire** _(advanced)_ — A wrapper that marks untrusted text inside a skill's input and warns when the model follows instructions hidden in it. For anyone whose skills read web pages, videos or documents.
- **Skill Pipeline Composer** _(intermediate 🎓)_ — A small YAML runner that chains skills together, for example rea-video breakdown, then a film style, then ffmpeg editing. For creators building multi-step media workflows.

#### AI Coding Tools

Interest is centered on model routing, running agents from other devices and review tooling: dsh-Go (+1167), open-code-review (+764), magpie (+518). Talk is about verification (80pts) and usage limits costing 2x to 10x (76pts).

**Gaps:** No clear breakdown of why a session used so much of the usage limit; Verification steps are ad hoc and not built into the agent loop; No mobile approval flow that works across different agents; Review results are not linked back to agent prompts

- **Usage Limit Explainer** _(beginner 🎓)_ — Parses agent session logs and shows which steps used the most tokens, such as large reads or retries, with suggested fixes. For Claude Code users who hit their limits.
- **Verify Gate** _(intermediate 🎓)_ — A hook that requires tests, type checks or screenshots to pass before an agent can mark a task done. For teams that want agent work they can rely on.
- **Pocket Approver** _(intermediate 🎓)_ — A phone notification app for approving or rejecting agent permission requests from any CLI. For developers who run long agent tasks.

#### Developer Tools

Tools for running and controlling agent fleets lead this category: orca (+1052), ECC (+902), chrome-devtools-mcp (+562), TokenEconomizer (+466). Privacy is also a concern, with the Windows 11 telemetry thread at 663pts.

**Gaps:** No way to see what OS telemetry reports about your dev tools; No shared dashboard for a fleet of agents; Agent-browser and DevTools MCP results can't be compared; Hard to keep a self-hosted Forgejo repo in sync with GitHub

- **DevTool Telemetry Inspector** _(intermediate 🎓)_ — A Windows utility that lists and toggles telemetry tied to developer tools and agents. For privacy-minded developers.
- **Fleet Timeline** _(intermediate 🎓)_ — A TUI that combines logs, costs and states from agents run by orca or similar tools into one timeline. For developers running several agents in parallel.
- **Forge Mirror Bot** _(intermediate 🎓)_ — Syncs issues and PRs both ways between a self-hosted Forgejo instance and a GitHub mirror. For self-hosters who still want GitHub contributions.

<!-- TRENDFORGE:END -->

## License

MIT
