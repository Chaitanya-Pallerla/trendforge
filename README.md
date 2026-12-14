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
## TrendForge daily report — 2026-12-14

_767 repositories and 205 discussions analyzed from api, hackernews, reddit, search, trending-daily, trending-weekly._

### 🔥 Trending technologies

| # | Topic | Momentum | Change (7d) | Leading repos |
|---|---|---|---|---|
| 1 | **AI Agents** | 49.1k | +28% | [orca](https://github.com/stablyai/orca), [sculta](https://github.com/wrong-nebula/sculta), [ARTEX](https://github.com/BaaRai/ARTEX) |
| 2 | **LLM Apps & RAG** | 43.4k | +30% | [orca](https://github.com/stablyai/orca), [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [FreeHand](https://github.com/microsoft/FreeHand) |
| 3 | **AI Coding Tools** | 41.3k | +20% | [orca](https://github.com/stablyai/orca), [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [FreeHand](https://github.com/microsoft/FreeHand) |
| 4 | **Developer Tools** | 31.1k | +16% | [orca](https://github.com/stablyai/orca), [sculta](https://github.com/wrong-nebula/sculta), [FreeHand](https://github.com/microsoft/FreeHand) |
| 5 | **MCP Tooling** | 25.0k | +10% | [sculta](https://github.com/wrong-nebula/sculta), [ARTEX](https://github.com/BaaRai/ARTEX), [hyperframes](https://github.com/heygen-com/hyperframes) |
| 6 | **Infra, Self-hosting & Security** | 23.8k | +85% | [Hentai-Park](https://github.com/twobirdsfly/Hentai-Park), [ARTEX](https://github.com/BaaRai/ARTEX), [tailremote](https://github.com/LewisOrton/tailremote) |
| 7 | **Web & App Frameworks** | 18.8k | +24% | [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [ARTEX](https://github.com/BaaRai/ARTEX), [openui](https://github.com/thesysdev/openui) |
| 8 | **Local Inference** | 15.8k | +91% | [Strata](https://github.com/Niko1221/Strata), [magnitude](https://github.com/magnitudedev/magnitude), [LangBot](https://github.com/langbot-app/LangBot) |

### 🚀 Top repositories today

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [stablyai/orca](https://github.com/stablyai/orca) | 181.9k | +3.1k today | A tool for running a fleet of coding agents such as Claude Code and Codex on your own subscription. |
| [ccch1mneyyy/dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) | 53.1k | +2.3k today | An Android client for DeepSeek Harness that runs on the phone itself or remotely controls DSH on a computer. |
| [wrong-nebula/sculta](https://github.com/wrong-nebula/sculta) | 25.3k | +3.2k today | A small pure-Rust headless 3D B-rep modeling engine with a CLI and MCP server, inspired by Blender. |
| [rokartur/rscode](https://github.com/rokartur/rscode) | 6.7k | +3.9k today | Visual Studio Code, rebuilt in Rust |
| [Niko1221/Strata](https://github.com/Niko1221/Strata) | 63.1k | +1.0k today | Big AI models on any consumer hardware: one-click install for Windows / Linux / Mac. Strata inference engine supports all Intel, AMD, Nvi… |
| [twobirdsfly/Hentai-Park](https://github.com/twobirdsfly/Hentai-Park) | 14.1k | +3.4k today | 跨平台成人内容聚合客户端：图集、视频、音声、小说与游戏资源，支持聚合搜索、排行榜、阅读播放、订阅追更、离线下载与隐私保护 \| Cross-platform adult content client for images, videos, asmr, novels and … |
| [BaaRai/ARTEX](https://github.com/BaaRai/ARTEX) | 41.0k | +1.2k today | An English translation of ARTEX, an autonomous AI penetration testing system written in Go. |
| [LewisOrton/tailremote](https://github.com/LewisOrton/tailremote) | 3.7k | +2.9k today | 0.5 MB native remote desktop (mac+win+linux/omarchy), ultra-low-latency, butter smooth, built on Tailscale. |
| [magnitudedev/magnitude](https://github.com/magnitudedev/magnitude) | 19.4k | +648 today | An open-source inference engine that splits models across GPU, RAM and SSD. |
| [microsoft/FreeHand](https://github.com/microsoft/FreeHand) | 11.6k | +435 today | A minimal agent harness with one bash tool, a short prompt, and model-managed context. |

### 🎓 For students

**Learn from these**

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [career-ops-hq/career-ops](https://github.com/career-ops-hq/career-ops) | 88.4k | +183 today | An open-source AI job search agent that runs locally in AI CLIs. |
| [datawhalechina/hello-agents](https://github.com/datawhalechina/hello-agents) | 89.9k | +71 today | A Chinese tutorial on building AI-native agents from scratch, from theory to practice. |
| [xiaoyang111222/cn-math-taxonomy](https://github.com/xiaoyang111222/cn-math-taxonomy) | 11.0k | +111 today | A knowledge graph for 10 Chinese K-12 subjects, with 4,068 topics, 6,429 prerequisite links and 16,419 questions. |
| [EbookFoundation/free-programming-books](https://github.com/EbookFoundation/free-programming-books) | 403.8k | +48 today | A large curated list of free programming books and learning resources in many languages. |
| [croffasia/itsaplan](https://github.com/croffasia/itsaplan) | 3.4k | +12 today | A self-hosted, open-source project management and issue tracker, similar to Linear and Plane, where teams and AI agents work together. |
| [nilbuild/developer-roadmap](https://github.com/nilbuild/developer-roadmap) | 373.8k | +42 today | Interactive roadmaps, guides and other educational content to help developers grow in their careers. |
| [practical-tutorials/project-based-learning](https://github.com/practical-tutorials/project-based-learning) | 291.5k | +48 today | Curated list of project-based tutorials |
| [DozenTwelve/Papermorph](https://github.com/DozenTwelve/Papermorph) | 3.2k | +28 today | An AI skill that turns books into animated, narrated, interactive web experiences |

**Make your first open-source contribution** (active projects with many `good first issue`s)

- [ggml-org/llama.cpp](https://github.com/ggml-org/llama.cpp/contribute) — 139.2k★ · C++
- [nexu-io/open-design](https://github.com/nexu-io/open-design/contribute) — 112.2k★ · TypeScript
- [rtk-ai/rtk](https://github.com/rtk-ai/rtk/contribute) — 89.8k★ · Rust
- [vllm-project/vllm](https://github.com/vllm-project/vllm/contribute) — 98.9k★ · Python
- [OpenHands/OpenHands](https://github.com/OpenHands/OpenHands/contribute) — 95.5k★ · TypeScript
- [elastic/elasticsearch](https://github.com/elastic/elasticsearch/contribute) — 79.5k★ · Java

### 💡 Build opportunities

#### AI Agents

Orca, which runs a fleet of coding agents, gained 6058 stars, and Microsoft's minimal FreeHand harness gained 4296. Skills like icm-architect (+1704) and last30days-skill (+936) show that people are packaging agent behavior as reusable skills. A 154-point HN thread on sovereign agents shows people are also worried about losing control of them.

**Gaps:** No standard way to see what a fleet of agents is doing and when it should be stopped; Skills have no quality or safety vetting before people install them; Plugins that claim free model access have no trust signals; No way to share structured context between harnesses

- **Skill Auditor** _(intermediate 🎓)_ — A CLI that statically scans agent skills for risky shell commands, network calls and prompt injection before you install them. Developers who install community skills would use it.
- **Fleet Flight Recorder** _(advanced)_ — A local timeline viewer that records each agent's commands, file changes and token use in orca-style fleets, with a kill switch for each agent. Teams running parallel coding agents would use it.
- **Harness Benchmark Kit** _(intermediate 🎓)_ — A repeatable set of small tasks that compares minimal harnesses like FreeHand against heavier ones on success rate and cost. Researchers and tool builders would use it.

#### LLM Apps & RAG

Discussion centers on UX and trust. 'LLM UI smells' got 1119 HN points, and a thread about Claude spending user tokens on bug reports got 592. A 329-point r/LocalLLaMA post shows that AI routers can leak private data.

**Gaps:** No checklist tool for LLM UI anti-patterns; Users can't see where their tokens go; Routers give no proof that data stays private; Free-model plugins have no verification

- **LLM UI Smell Checker** _(beginner 🎓)_ — A browser extension or lint rule set that flags common LLM UI anti-patterns in chat apps. Product developers would use it.
- **Token Ledger** _(intermediate 🎓)_ — A local proxy that labels every token spend by purpose and shows it on a dashboard. Heavy Claude and agent users would use it.
- **Router Canary** _(advanced)_ — A tool that sends unique trackable secrets through AI routers and watches for leaks. Privacy-minded teams would use it.

#### AI Coding Tools

Coding agents are spreading beyond code into diagrams, film, game characters and Blender shorts. Diagram-design (+902), lemo-opuscar (+805) and Reddit posts with 339 and 40 points show this. Fleet tools (orca) and mobile clients (dsh-Go, +1296) show developers want to run agents everywhere.

**Gaps:** Phone-based review and approval of agent output is limited; No visual regression check for agent-generated designs against a DESIGN.md; Agent-made media assets are hard to review and iterate on; Cost comparison across models is missing from switchers

- **DESIGN.md Linter** _(intermediate 🎓)_ — A tool that checks a generated UI's colors, type and spacing against a project's DESIGN.md and reports where they differ. Frontend developers using coding agents would use it.
- **Agent Approvals on Mobile** _(intermediate 🎓)_ — A small PWA that shows pending diffs from local coding agents and lets you approve or reject them from your phone. Developers away from their desk would use it.
- **Asset Review Board** _(beginner 🎓)_ — A gallery that collects the diagrams, clips and sprites agents produce, with versions and comments you can feed back to the agent. Creators using Claude Code for media would use it.

#### Developer Tools

Developer tooling is now built around agents. Agent skills like rust-anything (+569) and MCP plugins like agy-fast (+527) are gaining stars. Pure-Rust tools like photocraft and sculta show Rust's appeal for standalone apps.

**Gaps:** No shared measure of token savings across plugins; Migrations lack progress dashboards; Beginners lack agent-era git guidance; Headless creative engines lack previews

- **Token Savings Bench** _(intermediate 🎓)_ — A harness that measures turns, tokens and traffic with and without plugins like agy-fast. Developers choosing which plugins to install would use it.
- **Migration Progress Board** _(intermediate 🎓)_ — A dashboard that tracks which modules have been ported and which behavior tests pass during rust-anything-style migrations. Teams porting to Rust would use it.
- **Git for Agent Users** _(beginner 🎓)_ — An interactive tutorial that teaches git through reviewing and reverting changes made by an agent. Beginners would use it.

<!-- TRENDFORGE:END -->

## License

MIT
