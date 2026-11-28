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
## TrendForge daily report — 2026-11-28

_767 repositories and 91 discussions analyzed from api, hackernews, search, trending-daily, trending-weekly._

### 🔥 Trending technologies

| # | Topic | Momentum | Change (7d) | Leading repos |
|---|---|---|---|---|
| 1 | **AI Agents** | 32.9k | -27% | [ARTEX](https://github.com/BaaRai/ARTEX), [dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model), [firecrawl](https://github.com/firecrawl/firecrawl) |
| 2 | **AI Coding Tools** | 32.5k | -22% | [Claude-BugHunter](https://github.com/elementalsouls/Claude-BugHunter), [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [autoclip](https://github.com/zhouxiaoka/autoclip) |
| 3 | **LLM Apps & RAG** | 32.1k | -20% | [Claude-BugHunter](https://github.com/elementalsouls/Claude-BugHunter), [dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model), [firecrawl](https://github.com/firecrawl/firecrawl) |
| 4 | **MCP Tooling** | 20.4k | -15% | [ARTEX](https://github.com/BaaRai/ARTEX), [autoclip](https://github.com/zhouxiaoka/autoclip), [rust-anything](https://github.com/erkamyaman/rust-anything) |
| 5 | **Developer Tools** | 20.3k | +2% | [dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model), [last30days-skill](https://github.com/mvanhorn/last30days-skill), [CLI-Anything](https://github.com/HKUDS/CLI-Anything) |
| 6 | **Infra, Self-hosting & Security** | 19.1k | -8% | [Claude-BugHunter](https://github.com/elementalsouls/Claude-BugHunter), [ARTEX](https://github.com/BaaRai/ARTEX), [app-store-compliance](https://github.com/mjmirza/app-store-compliance) |
| 7 | **Web & App Frameworks** | 17.7k | -10% | [ARTEX](https://github.com/BaaRai/ARTEX), [Ghost-Downloader-3](https://github.com/XiaoYouChR/Ghost-Downloader-3), [superpowers](https://github.com/obra/superpowers) |
| 8 | **Local Inference** | 7.7k | -31% | [llm.asm](https://github.com/alesha-pro/llm.asm), [opensre](https://github.com/Tracer-Cloud/opensre), [linger](https://github.com/simplexai-labs/linger) |

### 🚀 Top repositories today

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [elementalsouls/Claude-BugHunter](https://github.com/elementalsouls/Claude-BugHunter) | 26.1k | +1.6k today | A Claude Code skill bundle for bug hunting and external red-team work - 85 skills, 16 slash commands, 681 disclosed-report patterns curat… |
| [BaaRai/ARTEX](https://github.com/BaaRai/ARTEX) | 23.6k | +1.3k today | Actively maintained ARTEX: AI autonomous penetration testing system. Self-hosted, model-agnostic, evidence-backed findings. Community con… |
| [Ebony-Vinyl/dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model) | 89.1k | +908 today | dsh plugin that claims free, unlimited access to frontier models with no API key. |
| [storytold/craft-anything](https://github.com/storytold/craft-anything) | 44.7k | +548 today | Rust project for understanding how software works and building your own. |
| [firecrawl/firecrawl](https://github.com/firecrawl/firecrawl) | 211.7k | +822 today | Knowledge infrastructure to make your agents smarter. Search, scrape and access 550+ data providers through one API. |
| [XiaoYouChR/Ghost-Downloader-3](https://github.com/XiaoYouChR/Ghost-Downloader-3) | 19.9k | +836 today | The only downloader you need. 下载器的集大成者。 |
| [obra/superpowers](https://github.com/obra/superpowers) | 328.3k | +922 today | An agentic skills framework & software development methodology that works. |
| [ccch1mneyyy/dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) | 33.3k | +630 today | An Android client for DeepSeek Harness that runs on the phone itself or remotely controls DSH on a computer. |
| [havenicec/google-qr-sms-helper](https://github.com/havenicec/google-qr-sms-helper) | 7.2k | +556 today | Chrome Extension (MV3) to switch Google's mandatory QR code verification back to standard 6-digit SMS verification via iPad Mini profile … |
| [mvanhorn/last30days-skill](https://github.com/mvanhorn/last30days-skill) | 76.4k | +675 today | AI agent skill that researches any topic across Reddit, X, YouTube, HN, Polymarket, and the web - then synthesizes a grounded summary |

### 🎓 For students

**Learn from these**

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [career-ops-hq/career-ops](https://github.com/career-ops-hq/career-ops) | 85.2k | +154 today | Open-source AI job search agent and job finder: scan job boards, score each job 1-5 against your CV before you apply, tailor an ATS-frien… |
| [openvinotoolkit/openvino](https://github.com/openvinotoolkit/openvino) | 13.0k | +151 today | OpenVINO™ is an open source toolkit for optimizing and deploying AI inference |
| [perixtar/Tech-OA-Interview-Questions](https://github.com/perixtar/Tech-OA-Interview-Questions) | 7.1k | +315 today | Daily updated list of Tech Company OAs and Interview Problems. Save your time from finding them all over the internet. |
| [xiaoyang111222/cn-math-taxonomy](https://github.com/xiaoyang111222/cn-math-taxonomy) | 9.4k | +74 today | 中小学 11 学科知识图谱数据集（JSON）：4,231 知识点、6,700 条先修关系、17,071 道题；对齐国家课程标准与人教版/统编版教材，含沪教版等版本映射。CC BY-NC 4.0。 |
| [datawhalechina/hello-agents](https://github.com/datawhalechina/hello-agents) | 88.1k | +72 today | 📚 《从零开始构建智能体》——从零开始的智能体原理与实践教程 |
| [practical-tutorials/project-based-learning](https://github.com/practical-tutorials/project-based-learning) | 290.6k | +60 today | Curated list of project-based tutorials |
| [jwasham/coding-interview-university](https://github.com/jwasham/coding-interview-university) | 365.1k | +28 today | A complete computer science study plan to become a software engineer. |
| [nilbuild/developer-roadmap](https://github.com/nilbuild/developer-roadmap) | 372.9k | +58 today | Interactive roadmaps, guides and other educational content to help developers grow in their careers. |

**Make your first open-source contribution** (active projects with many `good first issue`s)

- [Gathin23/cleanyourtv](https://github.com/Gathin23/cleanyourtv/contribute) — 61.5k★ · Python
- [nexu-io/open-design](https://github.com/nexu-io/open-design/contribute) — 109.9k★ · TypeScript
- [rtk-ai/rtk](https://github.com/rtk-ai/rtk/contribute) — 88.0k★ · Rust
- [OpenHands/OpenHands](https://github.com/OpenHands/OpenHands/contribute) — 94.5k★ · TypeScript
- [ggml-org/llama.cpp](https://github.com/ggml-org/llama.cpp/contribute) — 136.4k★ · C++
- [vllm-project/vllm](https://github.com/vllm-project/vllm/contribute) — 97.7k★ · Python

### 💡 Build opportunities

#### AI Agents

Growth is going to tools that give agents new abilities. vercel-labs/agent-desktop (+12120), cloudflare/security-audit-skill (+10695) and NVIDIA/auto-ontology (+10159) gained the most stars. Skill collections are also growing fast: mattpocock/skills has 319861★ (+9800), and claude-mem added +5130.

**Gaps:** No way to test or score whether a skill actually improves agent output; Skills from different repos can conflict or duplicate each other, and nothing manages that; Hard to see what agents with desktop or VM access actually did; Multi-agent setups are hard to debug once they reach dozens of agents

- **Skill Bench** _(intermediate 🎓)_ — A harness that runs the same tasks with and without a skill and reports the difference in results. Skill authors and teams choosing skills would use it.
- **Skill Lockfile** _(beginner 🎓)_ — A CLI that installs skills from several repos, pins their versions and flags overlapping or conflicting instructions. Developers mixing skill packs would use it.
- **Agent Action Replay** _(advanced)_ — A recorder that captures accessibility-tree actions from desktop and browser agents and lets users replay them step by step. Teams auditing computer-use agents would use it.

#### AI Coding Tools

Coding agents are being extended with design skills (hallmark +5987), memory (claude-mem +5130) and workflow tools like worktrunk (+2395) and pr-agent (+1822). magpie (33214★) shows developers want to switch the model behind each agent.

**Gaps:** No cost or quality comparison when switching models behind an agent; Background agents need better escalation and approval inboxes; Skills and memory don't carry over between Claude Code, Cursor and Codex

- **Model Swap Benchmarks** _(intermediate 🎓)_ — A runner that sends the same coding task to the same agent with different backend models and compares the diffs, test results and cost. Developers using magpie-style routing would use it.
- **Agent Approval Inbox** _(beginner 🎓)_ — A mobile or web inbox that collects decision cards from background coding agents in one place. Solo developers running agent-autoloop would use it.
- **Cross-Agent Skill Sync** _(beginner 🎓)_ — A converter that keeps skills and rules files in sync across Claude Code, Cursor and Codex. Teams using more than one agent would use it.

#### LLM Apps & RAG

Users want output that doesn't look AI-generated and agents that remember context. hallmark (+5987) and unslop target generic AI design, and claude-mem (+5130) handles memory. Interest in structured reasoning over data also appears in auto-ontology (+10159).

**Gaps:** No objective way to measure whether a design looks AI-generated; Memory plugins don't let users inspect or edit what was stored; Few ways to connect ontology layers to existing RAG stacks

- **Slop Score** _(intermediate 🎓)_ — A tool that screenshots a UI and scores it on common AI-generated design patterns, so users can compare results before and after applying hallmark or unslop. Designers and agent users would use it.
- **Memory Inspector** _(beginner 🎓)_ — A local UI for browsing, editing and deleting the compressed sessions stored by claude-mem-style plugins. Heavy agent users would use it.
- **Ontology-to-RAG Adapter** _(advanced)_ — A library that adds results from an auto-ontology graph to vector search retrieval. RAG builders would use it.

#### MCP Tooling

Creative desktop apps are shipping with MCP built in, such as Concat for video and SolidCraft for CAD. Agent control of apps is also growing fast (agent-desktop +12120, Scrapling +8226), and Anthropic now runs an official plugin directory (46648★).

**Gaps:** No standard test suite for MCP servers built into apps; Long-running creative MCP operations have no undo or preview; Hard to find MCP-enabled apps outside the official directory

- **MCP Conformance Tester** _(intermediate 🎓)_ — A CLI that checks an MCP server's schemas, error handling and timeouts. Developers adding MCP to apps like Concat or SolidCraft would use it.
- **MCP Dry-Run Proxy** _(advanced)_ — A proxy that logs tool calls, previews them and lets users roll back destructive calls before they reach the app. Creators who give agents control of editors would use it.
- **MCP App Index** _(beginner 🎓)_ — A searchable list of desktop apps that support MCP, with their capabilities and setup snippets. Agent users would use it.

<!-- TRENDFORGE:END -->

## License

MIT
