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
## TrendForge daily report — 2026-11-13

_787 repositories and 248 discussions analyzed from api, hackernews, reddit, search, trending-daily, trending-weekly._

### 🔥 Trending technologies

| # | Topic | Momentum | Change (7d) | Leading repos |
|---|---|---|---|---|
| 1 | **AI Agents** | 21.5k | new | [security-audit-skill](https://github.com/cloudflare/security-audit-skill), [OpenMausBot](https://github.com/milind-soni/OpenMausBot), [skills](https://github.com/mattpocock/skills) |
| 2 | **Developer Tools** | 14.1k | new | [sherlock](https://github.com/sherlock-project/sherlock), [agent-desktop](https://github.com/vercel-labs/agent-desktop), [agent-browser](https://github.com/vercel-labs/agent-browser) |
| 3 | **Infra, Self-hosting & Security** | 12.7k | new | [sherlock](https://github.com/sherlock-project/sherlock), [security-audit-skill](https://github.com/cloudflare/security-audit-skill), [OpenMausBot](https://github.com/milind-soni/OpenMausBot) |
| 4 | **AI Coding Tools** | 11.9k | new | [OpenMausBot](https://github.com/milind-soni/OpenMausBot), [modern-web-guidance-src](https://github.com/GoogleChrome/modern-web-guidance-src), [cleanyourtv](https://github.com/Gathin23/cleanyourtv) |
| 5 | **LLM Apps & RAG** | 10.6k | new | [auto-ontology](https://github.com/NVIDIA/auto-ontology), [daily_stock_analysis](https://github.com/ZhuLinsen/daily_stock_analysis), [free-claude-code](https://github.com/Alishahryar1/free-claude-code) |
| 6 | **Web & App Frameworks** | 7.1k | new | [OpenMausBot](https://github.com/milind-soni/OpenMausBot), [auto-ontology](https://github.com/NVIDIA/auto-ontology), [codex-security](https://github.com/openai/codex-security) |
| 7 | **MCP Tooling** | 6.9k | new | [agent-desktop](https://github.com/vercel-labs/agent-desktop), [OpenBot](https://github.com/CopilotKit/OpenBot), [qwen-code](https://github.com/QwenLM/qwen-code) |
| 8 | **Browser Agents** | 2.4k | new | [agent-browser](https://github.com/vercel-labs/agent-browser), [OpenBot](https://github.com/CopilotKit/OpenBot), [chrome-devtools-mcp](https://github.com/ChromeDevTools/chrome-devtools-mcp) |

### 🚀 Top repositories today

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [sherlock-project/sherlock](https://github.com/sherlock-project/sherlock) | 110.9k | +14.4k this week | Python CLI that searches social networks for accounts matching a username. |
| [cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill) | 71.6k | +10.7k this week | Skill that lets a coding agent run multi-phase security audits and output machine-readable findings. |
| [milind-soni/OpenMausBot](https://github.com/milind-soni/OpenMausBot) | 22.0k | +9.1k this week | Open-source alternative to Grok Bot that gives bots a virtual machine to use. |
| [mattpocock/skills](https://github.com/mattpocock/skills) | 323.5k | +8.7k this week | Matt Pocock's personal set of agent skills for engineering work. |
| [GoogleChrome/modern-web-guidance-src](https://github.com/GoogleChrome/modern-web-guidance-src) | 4.3k | +1.9k today | Keep your coding agent up to date with the latest web best practices |
| [vercel-labs/agent-desktop](https://github.com/vercel-labs/agent-desktop) | 23.1k | +6.4k this week | Rust CLI that lets AI agents use desktop apps through the OS accessibility tree. |
| [anthropics/skills](https://github.com/anthropics/skills) | 194.0k | +6.1k this week | Anthropic's public repository of Agent Skills for Claude. |
| [NVIDIA/auto-ontology](https://github.com/NVIDIA/auto-ontology) | 12.4k | +5.8k this week | Python framework for building graph-based semantic reasoning layers over data. |
| [ZhuLinsen/daily_stock_analysis](https://github.com/ZhuLinsen/daily_stock_analysis) | 71.3k | +272 today | LLM 驱动的多市场股票智能分析系统：多源行情、实时新闻、决策看板与自动推送，支持零成本定时运行。 LLM-powered multi-market stock analysis system with multi-source market data, real-time… |
| [vercel-labs/agent-browser](https://github.com/vercel-labs/agent-browser) | 50.6k | +4.6k this week | Rust CLI that lets AI agents drive a browser through the accessibility tree. |

### 🎓 For students

**Learn from these**

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [freeCodeCamp/freeCodeCamp](https://github.com/freeCodeCamp/freeCodeCamp) | 459.1k |  | freeCodeCamp.org's open-source codebase and curriculum. Learn math, programming, and computer science for free. |
| [EbookFoundation/free-programming-books](https://github.com/EbookFoundation/free-programming-books) | 401.5k |  | :books: Freely available programming books |
| [nilbuild/developer-roadmap](https://github.com/nilbuild/developer-roadmap) | 371.9k |  | Interactive roadmaps, guides and other educational content to help developers grow in their careers. |
| [jwasham/coding-interview-university](https://github.com/jwasham/coding-interview-university) | 364.3k |  | A complete computer science study plan to become a software engineer. |
| [practical-tutorials/project-based-learning](https://github.com/practical-tutorials/project-based-learning) | 289.7k |  | Curated list of project-based tutorials |
| [TheAlgorithms/Python](https://github.com/TheAlgorithms/Python) | 226.1k |  | All Algorithms implemented in Python |
| [getify/You-Dont-Know-JS](https://github.com/getify/You-Dont-Know-JS) | 184.8k |  | A book series (2 published editions) on the JS language. |
| [krahets/hello-algo](https://github.com/krahets/hello-algo) | 132.3k |  | 《Hello 算法》：动画图解、一键运行的数据结构与算法教程。支持简中、繁中、English、日本語，提供 Python, Java, C++, C, C#, JS, Go, Swift, Rust, Ruby, Kotlin, TS, Dart 等代码实现 |

**Make your first open-source contribution** (active projects with many `good first issue`s)

- [microsoft/vscode](https://github.com/microsoft/vscode/contribute) — 195.4k★ · TypeScript
- [langgenius/dify](https://github.com/langgenius/dify/contribute) — 161.1k★ · Python
- [vercel/next.js](https://github.com/vercel/next.js/contribute) — 143.5k★ · JavaScript
- [excalidraw/excalidraw](https://github.com/excalidraw/excalidraw/contribute) — 135.6k★ · TypeScript
- [ggml-org/llama.cpp](https://github.com/ggml-org/llama.cpp/contribute) — 134.8k★ · C++
- [nexu-io/open-design](https://github.com/nexu-io/open-design/contribute) — 107.5k★ · TypeScript

### 💡 Build opportunities

#### AI Agents

Growth is going to tools that give agents new abilities. vercel-labs/agent-desktop (+12120), cloudflare/security-audit-skill (+10695) and NVIDIA/auto-ontology (+10159) gained the most stars. Skill collections are also growing fast: mattpocock/skills has 319861★ (+9800), and claude-mem added +5130.

**Gaps:** No way to test or score whether a skill actually improves agent output; Skills from different repos can conflict or duplicate each other, and nothing manages that; Hard to see what agents with desktop or VM access actually did; Multi-agent setups are hard to debug once they reach dozens of agents

- **Skill Bench** _(intermediate 🎓)_ — A harness that runs the same tasks with and without a skill and reports the difference in results. Skill authors and teams choosing skills would use it.
- **Skill Lockfile** _(beginner 🎓)_ — A CLI that installs skills from several repos, pins their versions and flags overlapping or conflicting instructions. Developers mixing skill packs would use it.
- **Agent Action Replay** _(advanced)_ — A recorder that captures accessibility-tree actions from desktop and browser agents and lets users replay them step by step. Teams auditing computer-use agents would use it.

#### Developer Tools

Rust CLIs built for agents lead this category: agent-desktop gained +12120 and worktrunk gained +2395. Worktree management and PR review (pr-agent, +1822) point to developers running several agents in parallel. sherlock (+4267) is still drawing strong interest.

**Gaps:** No dashboard showing which agent is working in which worktree; AI-written PRs are hard to tie back to the agent session that produced them; No simple check of whether a tool's claims are legitimate (for example, dsh-our-free-model's claim of free, unlimited model access with no API key)

- **Worktree Board** _(beginner 🎓)_ — A terminal UI that shows each Git worktree with its branch, the agent running in it, its diff size and test status. Developers running parallel agents would use it.
- **PR Provenance** _(intermediate 🎓)_ — A git hook plus a GitHub Action that attaches a summary of the agent session and its prompts to each PR. Reviewers using pr-agent-style tools would use it.
- **Repo Trust Check** _(intermediate 🎓)_ — A CLI that reviews a plugin repo before installation, checking its network calls, credential use and install scripts. Developers trying trending plugins would use it.

#### Infra, Self-hosting & Security

Security work is moving into agents: cloudflare/security-audit-skill gained +10695. Sandboxes for agents are also active (OpenSandbox +168, OpenMausBot +1587), and OSINT tools like sherlock (+4267) keep growing.

**Gaps:** Machine-readable audit findings don't feed into existing issue trackers or SARIF dashboards; Agent sandboxes don't show which network destinations an agent contacts; No guidance on responsible use of OSINT username searches

- **Audit Findings Bridge** _(beginner 🎓)_ — A converter that turns security-audit-skill output into SARIF and GitHub issues, and removes duplicates across runs. Security engineers would use it.
- **Sandbox Egress Monitor** _(advanced)_ — A sniffnet-style view of the network traffic leaving an OpenSandbox or bot VM, with allow-list alerts. Teams self-hosting agents would use it.
- **Self Exposure Check** _(intermediate 🎓)_ — A privacy tool that runs only on your own username or device and suggests cleanup steps, combining username searches with NOIR-style app audits. Privacy-minded individuals would use it.

#### AI Coding Tools

Coding agents are being extended with design skills (hallmark +5987), memory (claude-mem +5130) and workflow tools like worktrunk (+2395) and pr-agent (+1822). magpie (33214★) shows developers want to switch the model behind each agent.

**Gaps:** No cost or quality comparison when switching models behind an agent; Background agents need better escalation and approval inboxes; Skills and memory don't carry over between Claude Code, Cursor and Codex

- **Model Swap Benchmarks** _(intermediate 🎓)_ — A runner that sends the same coding task to the same agent with different backend models and compares the diffs, test results and cost. Developers using magpie-style routing would use it.
- **Agent Approval Inbox** _(beginner 🎓)_ — A mobile or web inbox that collects decision cards from background coding agents in one place. Solo developers running agent-autoloop would use it.
- **Cross-Agent Skill Sync** _(beginner 🎓)_ — A converter that keeps skills and rules files in sync across Claude Code, Cursor and Codex. Teams using more than one agent would use it.

<!-- TRENDFORGE:END -->

## License

MIT
