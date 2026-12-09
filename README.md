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
## TrendForge daily report — 2026-12-09

_759 repositories and 101 discussions analyzed from api, hackernews, search, trending-daily, trending-weekly._

### 🔥 Trending technologies

| # | Topic | Momentum | Change (7d) | Leading repos |
|---|---|---|---|---|
| 1 | **AI Agents** | 31.4k | -3% | [orca](https://github.com/stablyai/orca), [awesome-design-md](https://github.com/VoltAgent/awesome-design-md), [ARTEX](https://github.com/BaaRai/ARTEX) |
| 2 | **AI Coding Tools** | 27.5k | -15% | [orca](https://github.com/stablyai/orca), [awesome-design-md](https://github.com/VoltAgent/awesome-design-md), [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) |
| 3 | **LLM Apps & RAG** | 26.5k | -18% | [orca](https://github.com/stablyai/orca), [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model) |
| 4 | **Developer Tools** | 22.1k | +12% | [orca](https://github.com/stablyai/orca), [dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model), [sculta](https://github.com/wrong-nebula/sculta) |
| 5 | **MCP Tooling** | 15.8k | -20% | [ARTEX](https://github.com/BaaRai/ARTEX), [sculta](https://github.com/wrong-nebula/sculta), [rust-anything](https://github.com/erkamyaman/rust-anything) |
| 6 | **Web & App Frameworks** | 10.0k | -45% | [ARTEX](https://github.com/BaaRai/ARTEX), [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [openui](https://github.com/thesysdev/openui) |
| 7 | **Infra, Self-hosting & Security** | 9.0k | -51% | [ARTEX](https://github.com/BaaRai/ARTEX), [cleanyourtv](https://github.com/Gathin23/cleanyourtv), [infisical](https://github.com/Infisical/infisical) |
| 8 | **Local Inference** | 7.2k | +6% | [magnitude](https://github.com/magnitudedev/magnitude), [basalt](https://github.com/jesdga95/basalt), [llama.cpp](https://github.com/ggml-org/llama.cpp) |

### 🚀 Top repositories today

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [stablyai/orca](https://github.com/stablyai/orca) | 166.9k | +1.5k today | A tool for running a fleet of coding agents such as Claude Code and Codex on your own subscription. |
| [larpcity/larp](https://github.com/larpcity/larp) | 12.3k | +1.6k today | A GPL source release of a compatibility layer that maps Xbox Series D3D12 to Windows. |
| [VoltAgent/awesome-design-md](https://github.com/VoltAgent/awesome-design-md) | 137.6k | +413 today | A collection of DESIGN.md files based on popular brand design systems. |
| [magnitudedev/magnitude](https://github.com/magnitudedev/magnitude) | 13.3k | +1.4k today | An open-source inference engine that splits models across GPU, RAM and SSD. |
| [BaaRai/ARTEX](https://github.com/BaaRai/ARTEX) | 35.0k | +389 today | An English translation of ARTEX, an autonomous AI penetration testing system written in Go. |
| [ccch1mneyyy/dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) | 41.0k | +359 today | An Android client for DeepSeek Harness that runs on the phone itself or remotely controls DSH on a computer. |
| [RinDig/icm-architect](https://github.com/RinDig/icm-architect) | 10.1k | +1.7k today | An agent skill that turns a process or idea into an ICM workspace, using folder structure as agent architecture. |
| [Ebony-Vinyl/dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model) | 96.1k | +187 today | dsh plugin that claims free, unlimited access to frontier models with no API key. |
| [wrong-nebula/sculta](https://github.com/wrong-nebula/sculta) | 14.1k | +667 today | A small pure-Rust headless 3D B-rep modeling engine with a CLI and MCP server, inspired by Blender. |
| [ersinkoc/phonebox](https://github.com/ersinkoc/phonebox) | 14.3k | +320 today | Turns an old Android phone into a desk panel and touch control deck for Windows, Linux and macOS, with 124 widgets. |

### 🎓 For students

**Learn from these**

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [VoltAgent/awesome-design-md](https://github.com/VoltAgent/awesome-design-md) | 137.6k | +413 today | A collection of DESIGN.md files based on popular brand design systems. |
| [career-ops-hq/career-ops](https://github.com/career-ops-hq/career-ops) | 87.4k | +128 today | An open-source AI job search agent that runs locally in AI CLIs. |
| [datawhalechina/hello-agents](https://github.com/datawhalechina/hello-agents) | 89.5k | +68 today | A Chinese tutorial on building AI-native agents from scratch, from theory to practice. |
| [l0K1ngg/how-to-train-your-gpt-zh](https://github.com/l0K1ngg/how-to-train-your-gpt-zh) | 636 | +19 today | How to Train Your GPT 中文版：从零手写一个 GPT（分词、注意力、训练、推理、LoRA/QLoRA/DPO 微调），每行代码都有中文注释 |
| [EbookFoundation/free-programming-books](https://github.com/EbookFoundation/free-programming-books) | 403.5k | +42 today | A large curated list of free programming books and learning resources in many languages. |
| [amitshekhariitbhu/forward-deployed-engineer-roadmap](https://github.com/amitshekhariitbhu/forward-deployed-engineer-roadmap) | 1.4k | +24 today | Forward Deployed Engineer Roadmap - A step-by-step roadmap to become a Forward Deployed Engineer (FDE) in AI, with a blog for every topic. |
| [xiaoyang111222/cn-math-taxonomy](https://github.com/xiaoyang111222/cn-math-taxonomy) | 10.3k | +31 today | A knowledge graph for 10 Chinese K-12 subjects, with 4,068 topics, 6,429 prerequisite links and 16,419 questions. |
| [croffasia/itsaplan](https://github.com/croffasia/itsaplan) | 3.3k | +23 today | A self-hosted, open-source project management and issue tracker, similar to Linear and Plane, where teams and AI agents work together. |

**Make your first open-source contribution** (active projects with many `good first issue`s)

- [ggml-org/llama.cpp](https://github.com/ggml-org/llama.cpp/contribute) — 138.3k★ · C++
- [nexu-io/open-design](https://github.com/nexu-io/open-design/contribute) — 111.6k★ · TypeScript
- [rtk-ai/rtk](https://github.com/rtk-ai/rtk/contribute) — 89.2k★ · Rust
- [vllm-project/vllm](https://github.com/vllm-project/vllm/contribute) — 98.5k★ · Python
- [OpenHands/OpenHands](https://github.com/OpenHands/OpenHands/contribute) — 95.2k★ · TypeScript
- [excalidraw/excalidraw](https://github.com/excalidraw/excalidraw/contribute) — 137.1k★ · TypeScript

### 💡 Build opportunities

#### AI Agents

Orca, which runs a fleet of coding agents, gained 6058 stars, and Microsoft's minimal FreeHand harness gained 4296. Skills like icm-architect (+1704) and last30days-skill (+936) show that people are packaging agent behavior as reusable skills. A 154-point HN thread on sovereign agents shows people are also worried about losing control of them.

**Gaps:** No standard way to see what a fleet of agents is doing and when it should be stopped; Skills have no quality or safety vetting before people install them; Plugins that claim free model access have no trust signals; No way to share structured context between harnesses

- **Skill Auditor** _(intermediate 🎓)_ — A CLI that statically scans agent skills for risky shell commands, network calls and prompt injection before you install them. Developers who install community skills would use it.
- **Fleet Flight Recorder** _(advanced)_ — A local timeline viewer that records each agent's commands, file changes and token use in orca-style fleets, with a kill switch for each agent. Teams running parallel coding agents would use it.
- **Harness Benchmark Kit** _(intermediate 🎓)_ — A repeatable set of small tasks that compares minimal harnesses like FreeHand against heavier ones on success rate and cost. Researchers and tool builders would use it.

#### AI Coding Tools

Coding agents are spreading beyond code into diagrams, film, game characters and Blender shorts. Diagram-design (+902), lemo-opuscar (+805) and Reddit posts with 339 and 40 points show this. Fleet tools (orca) and mobile clients (dsh-Go, +1296) show developers want to run agents everywhere.

**Gaps:** Phone-based review and approval of agent output is limited; No visual regression check for agent-generated designs against a DESIGN.md; Agent-made media assets are hard to review and iterate on; Cost comparison across models is missing from switchers

- **DESIGN.md Linter** _(intermediate 🎓)_ — A tool that checks a generated UI's colors, type and spacing against a project's DESIGN.md and reports where they differ. Frontend developers using coding agents would use it.
- **Agent Approvals on Mobile** _(intermediate 🎓)_ — A small PWA that shows pending diffs from local coding agents and lets you approve or reject them from your phone. Developers away from their desk would use it.
- **Asset Review Board** _(beginner 🎓)_ — A gallery that collects the diagrams, clips and sprites agents produce, with versions and comments you can feed back to the agent. Creators using Claude Code for media would use it.

#### LLM Apps & RAG

Discussion centers on UX and trust. 'LLM UI smells' got 1119 HN points, and a thread about Claude spending user tokens on bug reports got 592. A 329-point r/LocalLLaMA post shows that AI routers can leak private data.

**Gaps:** No checklist tool for LLM UI anti-patterns; Users can't see where their tokens go; Routers give no proof that data stays private; Free-model plugins have no verification

- **LLM UI Smell Checker** _(beginner 🎓)_ — A browser extension or lint rule set that flags common LLM UI anti-patterns in chat apps. Product developers would use it.
- **Token Ledger** _(intermediate 🎓)_ — A local proxy that labels every token spend by purpose and shows it on a dashboard. Heavy Claude and agent users would use it.
- **Router Canary** _(advanced)_ — A tool that sends unique trackable secrets through AI routers and watches for leaks. Privacy-minded teams would use it.

#### Developer Tools

Developer tooling is now built around agents. Agent skills like rust-anything (+569) and MCP plugins like agy-fast (+527) are gaining stars. Pure-Rust tools like photocraft and sculta show Rust's appeal for standalone apps.

**Gaps:** No shared measure of token savings across plugins; Migrations lack progress dashboards; Beginners lack agent-era git guidance; Headless creative engines lack previews

- **Token Savings Bench** _(intermediate 🎓)_ — A harness that measures turns, tokens and traffic with and without plugins like agy-fast. Developers choosing which plugins to install would use it.
- **Migration Progress Board** _(intermediate 🎓)_ — A dashboard that tracks which modules have been ported and which behavior tests pass during rust-anything-style migrations. Teams porting to Rust would use it.
- **Git for Agent Users** _(beginner 🎓)_ — An interactive tutorial that teaches git through reviewing and reverting changes made by an agent. Beginners would use it.

<!-- TRENDFORGE:END -->

## License

MIT
