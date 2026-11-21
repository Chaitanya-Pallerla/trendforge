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
## TrendForge daily report — 2026-11-21

_758 repositories and 242 discussions analyzed from api, hackernews, reddit, search, trending-daily, trending-weekly._

### 🔥 Trending technologies

| # | Topic | Momentum | Change (7d) | Leading repos |
|---|---|---|---|---|
| 1 | **AI Agents** | 34.7k | +26% | [dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model), [SoduWork](https://github.com/mdiri-ai/SoduWork), [univer](https://github.com/dream-num/univer) |
| 2 | **LLM Apps & RAG** | 33.4k | +91% | [Claude-BugHunter](https://github.com/elementalsouls/Claude-BugHunter), [dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model), [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) |
| 3 | **AI Coding Tools** | 33.0k | +75% | [Claude-BugHunter](https://github.com/elementalsouls/Claude-BugHunter), [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [SoduWork](https://github.com/mdiri-ai/SoduWork) |
| 4 | **MCP Tooling** | 17.2k | +122% | [SoduWork](https://github.com/mdiri-ai/SoduWork), [rust-anything](https://github.com/erkamyaman/rust-anything), [ARTEX](https://github.com/BaaRai/ARTEX) |
| 5 | **Infra, Self-hosting & Security** | 16.2k | +28% | [Claude-BugHunter](https://github.com/elementalsouls/Claude-BugHunter), [SoduWork](https://github.com/mdiri-ai/SoduWork), [ARTEX](https://github.com/BaaRai/ARTEX) |
| 6 | **Developer Tools** | 16.0k | -14% | [dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model), [rust-anything](https://github.com/erkamyaman/rust-anything), [photocraft](https://github.com/storytold/photocraft) |
| 7 | **Web & App Frameworks** | 14.6k | +21% | [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [rust-anything](https://github.com/erkamyaman/rust-anything), [ARTEX](https://github.com/BaaRai/ARTEX) |
| 8 | **Local Inference** | 8.4k | +165% | [linger](https://github.com/simplexai-labs/linger), [blender-ai-mcp-addon](https://github.com/bookwjitchieni1986/blender-ai-mcp-addon), [neonclipping](https://github.com/iamajmeena/neonclipping) |

### 🚀 Top repositories today

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [elementalsouls/Claude-BugHunter](https://github.com/elementalsouls/Claude-BugHunter) | 15.3k | +1.8k today | A Claude Code skill bundle for bug bounty and red-team work, with 82 skills and 681 disclosed-report patterns. |
| [Ebony-Vinyl/dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model) | 82.8k | +995 today | dsh plugin that claims free, unlimited access to frontier models with no API key. |
| [storytold/craft-anything](https://github.com/storytold/craft-anything) | 40.0k | +798 today | Rust project for understanding how software works and building your own. |
| [ccch1mneyyy/dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) | 29.4k | +603 today | An Android client for DeepSeek Harness that runs on the phone itself or remotely controls DSH on a computer. |
| [anefzaoui/misterdownloadmanager](https://github.com/anefzaoui/misterdownloadmanager) | 15.0k | +893 today | A cross-platform download manager written in Rust with an egui interface. |
| [mdiri-ai/SoduWork](https://github.com/mdiri-ai/SoduWork) | 6.3k | +898 today | The AI-native engine for teams and their agents. Multi-harness, multi-agent, self-hosted. |
| [dream-num/univer](https://github.com/dream-num/univer) | 31.0k | +170 today | An open-source office SDK for spreadsheets, docs and boards that can be embedded in other products. |
| [heydamir/unslop](https://github.com/heydamir/unslop) | 19.6k | +558 today | A Claude skill that redesigns generic, AI-looking UI into a more polished interface. |
| [erkamyaman/rust-anything](https://github.com/erkamyaman/rust-anything) | 7.1k | +1.0k today | Rewrite your whole app in Rust, one piece at a time, checked against the original's recorded behavior at every step. CLIs, HTTP servers a… |
| [BaaRai/ARTEX](https://github.com/BaaRai/ARTEX) | 14.5k | +1.5k today | ARTEX - AI autonomous penetration testing system (English translation; upstream: Autumn-27/ARTEX, AGPL-3.0) |

### 🎓 For students

**Learn from these**

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [career-ops-hq/career-ops](https://github.com/career-ops-hq/career-ops) | 84.0k | +114 today | An open-source AI job search agent that runs locally in AI CLIs. |
| [xiaoyang111222/cn-math-taxonomy](https://github.com/xiaoyang111222/cn-math-taxonomy) | 8.8k | +107 today | 中小学 10 学科知识图谱查漏补缺：4,068 个知识点、6,429 条先修关系、16,419 道题。按国家课程标准逐条核对，诊断定位真正没学会的前置知识点，给出补学路径。 |
| [datawhalechina/hello-agents](https://github.com/datawhalechina/hello-agents) | 87.6k | +60 today | 📚 《从零开始构建智能体》——从零开始的智能体原理与实践教程 |
| [nilbuild/developer-roadmap](https://github.com/nilbuild/developer-roadmap) | 372.5k | +58 today | Interactive roadmaps, guides and other educational content to help developers grow in their careers. |
| [reacher-z/Awesome-REA](https://github.com/reacher-z/Awesome-REA) | 3.3k | +38 today | Curated tools, case studies and papers for reverse engineering websites, games, apps, binaries, firmware and protocols. Source-reviewed, … |
| [practical-tutorials/project-based-learning](https://github.com/practical-tutorials/project-based-learning) | 290.2k | +78 today | Curated list of project-based tutorials |
| [EbookFoundation/free-programming-books](https://github.com/EbookFoundation/free-programming-books) | 402.0k | +60 today | :books: Freely available programming books |
| [jwasham/coding-interview-university](https://github.com/jwasham/coding-interview-university) | 364.7k | +87 today | A complete computer science study plan to become a software engineer. |

**Make your first open-source contribution** (active projects with many `good first issue`s)

- [Gathin23/cleanyourtv](https://github.com/Gathin23/cleanyourtv/contribute) — 60.0k★ · Python
- [nexu-io/open-design](https://github.com/nexu-io/open-design/contribute) — 108.8k★ · TypeScript
- [ggml-org/llama.cpp](https://github.com/ggml-org/llama.cpp/contribute) — 135.9k★ · C++
- [rtk-ai/rtk](https://github.com/rtk-ai/rtk/contribute) — 87.4k★ · Rust
- [OpenHands/OpenHands](https://github.com/OpenHands/OpenHands/contribute) — 93.9k★ · TypeScript
- [vllm-project/vllm](https://github.com/vllm-project/vllm/contribute) — 97.3k★ · Python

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

#### MCP Tooling

MCP is spreading into creative and specialist apps: ffmpeg-skill (+1376), blender-ai-mcp-addon (+459) and chrome-devtools-mcp (+562). Knowledge tools like graphify (+615) and SEO servers show the protocol moving beyond coding.

**Gaps:** No way to declare an MCP server read-only or check permissions; Tool catalogs are scattered and unrated; No local tester that checks how a server behaves; No MCP server for CAD tools like solidcraft

- **MCP Inspector Bench** _(intermediate 🎓)_ — Connects to any MCP server, lists its tools, flags write and destructive actions and runs a smoke test on each tool. For server authors and adopters.
- **SolidCraft MCP** _(advanced 🎓)_ — An MCP server that exposes solidcraft's parametric CAD operations to agents. For makers who want text-driven 3D modeling.
- **Read-Only MCP Wrapper** _(beginner 🎓)_ — A proxy that blocks write-type tool calls on any MCP server according to a policy. For users connecting agents to production data.

<!-- TRENDFORGE:END -->

## License

MIT
