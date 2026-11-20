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
## TrendForge daily report — 2026-11-20

_756 repositories and 257 discussions analyzed from api, hackernews, reddit, search, trending-daily, trending-weekly._

### 🔥 Trending technologies

| # | Topic | Momentum | Change (7d) | Leading repos |
|---|---|---|---|---|
| 1 | **AI Agents** | 35.5k | +66% | [dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model), [SoduWork](https://github.com/mdiri-ai/SoduWork), [univer](https://github.com/dream-num/univer) |
| 2 | **AI Coding Tools** | 33.4k | +180% | [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [SoduWork](https://github.com/mdiri-ai/SoduWork), [rust-anything](https://github.com/erkamyaman/rust-anything) |
| 3 | **LLM Apps & RAG** | 31.0k | +192% | [dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model), [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [unslop](https://github.com/heydamir/unslop) |
| 4 | **Developer Tools** | 17.6k | +25% | [dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model), [rust-anything](https://github.com/erkamyaman/rust-anything), [photocraft](https://github.com/storytold/photocraft) |
| 5 | **MCP Tooling** | 16.7k | +143% | [SoduWork](https://github.com/mdiri-ai/SoduWork), [rust-anything](https://github.com/erkamyaman/rust-anything), [ffmpeg-skill](https://github.com/kajisho5/ffmpeg-skill) |
| 6 | **Web & App Frameworks** | 15.8k | +122% | [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [rust-anything](https://github.com/erkamyaman/rust-anything), [astryx](https://github.com/meta/astryx) |
| 7 | **Infra, Self-hosting & Security** | 14.0k | +10% | [SoduWork](https://github.com/mdiri-ai/SoduWork), [cleanyourtv](https://github.com/Gathin23/cleanyourtv), [Claude-BugHunter](https://github.com/elementalsouls/Claude-BugHunter) |
| 8 | **Local Inference** | 7.3k | +283% | [linger](https://github.com/simplexai-labs/linger), [yogurt](https://github.com/FrigadeHQ/yogurt), [blender-ai-mcp-addon](https://github.com/bookwjitchieni1986/blender-ai-mcp-addon) |

### 🚀 Top repositories today

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [Ebony-Vinyl/dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model) | 81.8k | +1.1k today | dsh plugin that claims free, unlimited access to frontier models with no API key. |
| [storytold/craft-anything](https://github.com/storytold/craft-anything) | 39.2k | +1.2k today | Rust project for understanding how software works and building your own. |
| [ccch1mneyyy/dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) | 28.8k | +886 today | An Android client for DeepSeek Harness that runs on the phone itself or remotely controls DSH on a computer. |
| [mdiri-ai/SoduWork](https://github.com/mdiri-ai/SoduWork) | 5.4k | +1.6k today | The AI-native engine for teams and their agents. Multi-harness, multi-agent, self-hosted. |
| [erkamyaman/rust-anything](https://github.com/erkamyaman/rust-anything) | 6.1k | +1.6k today | Rewrite your whole app in Rust, one piece at a time, checked against the original's recorded behavior at every step. CLIs, HTTP servers a… |
| [anefzaoui/misterdownloadmanager](https://github.com/anefzaoui/misterdownloadmanager) | 14.1k | +607 today | A cross-platform download manager written in Rust with an egui interface. |
| [dream-num/univer](https://github.com/dream-num/univer) | 30.9k | +467 today | An open-source office SDK for spreadsheets, docs and boards that can be embedded in other products. |
| [GoogleChrome/modern-web-guidance-src](https://github.com/GoogleChrome/modern-web-guidance-src) | 9.4k | +392 today | Source for web best-practice guidance meant to be fed to coding agents. |
| [heydamir/unslop](https://github.com/heydamir/unslop) | 19.0k | +491 today | A Claude skill that redesigns generic, AI-looking UI into a more polished interface. |
| [Gathin23/cleanyourtv](https://github.com/Gathin23/cleanyourtv) | 59.7k | +250 today | Tool that removes bloatware from Android or Google TV over Wi-Fi and adds an Apple TV-style home screen. |

### 🎓 For students

**Learn from these**

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [career-ops-hq/career-ops](https://github.com/career-ops-hq/career-ops) | 83.9k | +197 today | An open-source AI job search agent that runs locally in AI CLIs. |
| [xiaoyang111222/cn-math-taxonomy](https://github.com/xiaoyang111222/cn-math-taxonomy) | 8.7k | +72 today | 数学（小学到高中）、英语（三年级到高中）、初中物理的知识图谱：1644 个知识点、2403 条先修边、6723 道题，对齐课标，附自适应前置诊断。 |
| [datawhalechina/hello-agents](https://github.com/datawhalechina/hello-agents) | 87.5k | +93 today | 📚 《从零开始构建智能体》——从零开始的智能体原理与实践教程 |
| [reacher-z/Awesome-REA](https://github.com/reacher-z/Awesome-REA) | 3.2k | +45 today | Curated tools, case studies and papers for reverse engineering websites, games, apps, binaries, firmware and protocols. Source-reviewed, … |
| [nilbuild/developer-roadmap](https://github.com/nilbuild/developer-roadmap) | 372.4k | +72 today | Interactive roadmaps, guides and other educational content to help developers grow in their careers. |
| [practical-tutorials/project-based-learning](https://github.com/practical-tutorials/project-based-learning) | 290.1k | +68 today | Curated list of project-based tutorials |
| [EbookFoundation/free-programming-books](https://github.com/EbookFoundation/free-programming-books) | 401.9k | +65 today | :books: Freely available programming books |
| [luongnv89/claude-howto](https://github.com/luongnv89/claude-howto) | 47.5k | +26 today | A visual, example-driven guide to Claude Code — from basic concepts to advanced agents, with copy-paste templates that bring immediate va… |

**Make your first open-source contribution** (active projects with many `good first issue`s)

- [Gathin23/cleanyourtv](https://github.com/Gathin23/cleanyourtv/contribute) — 59.7k★ · Python
- [nexu-io/open-design](https://github.com/nexu-io/open-design/contribute) — 108.6k★ · TypeScript
- [ggml-org/llama.cpp](https://github.com/ggml-org/llama.cpp/contribute) — 135.8k★ · C++
- [rtk-ai/rtk](https://github.com/rtk-ai/rtk/contribute) — 87.3k★ · Rust
- [OpenHands/OpenHands](https://github.com/OpenHands/OpenHands/contribute) — 93.9k★ · TypeScript
- [excalidraw/excalidraw](https://github.com/excalidraw/excalidraw/contribute) — 136.0k★ · TypeScript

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

#### Developer Tools

Tools for running and controlling agent fleets lead this category: orca (+1052), ECC (+902), chrome-devtools-mcp (+562), TokenEconomizer (+466). Privacy is also a concern, with the Windows 11 telemetry thread at 663pts.

**Gaps:** No way to see what OS telemetry reports about your dev tools; No shared dashboard for a fleet of agents; Agent-browser and DevTools MCP results can't be compared; Hard to keep a self-hosted Forgejo repo in sync with GitHub

- **DevTool Telemetry Inspector** _(intermediate 🎓)_ — A Windows utility that lists and toggles telemetry tied to developer tools and agents. For privacy-minded developers.
- **Fleet Timeline** _(intermediate 🎓)_ — A TUI that combines logs, costs and states from agents run by orca or similar tools into one timeline. For developers running several agents in parallel.
- **Forge Mirror Bot** _(intermediate 🎓)_ — Syncs issues and PRs both ways between a self-hosted Forgejo instance and a GitHub mirror. For self-hosters who still want GitHub contributions.

<!-- TRENDFORGE:END -->

## License

MIT
