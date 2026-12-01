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
## TrendForge daily report — 2026-12-01

_794 repositories and 263 discussions analyzed from api, hackernews, reddit, search, trending-daily, trending-weekly._

### 🔥 Trending technologies

| # | Topic | Momentum | Change (7d) | Leading repos |
|---|---|---|---|---|
| 1 | **AI Agents** | 33.5k | -4% | [ARTEX](https://github.com/BaaRai/ARTEX), [dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model), [superpowers](https://github.com/obra/superpowers) |
| 2 | **AI Coding Tools** | 33.0k | +1% | [Claude-BugHunter](https://github.com/elementalsouls/Claude-BugHunter), [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [diagram-design](https://github.com/cathrynlavery/diagram-design) |
| 3 | **LLM Apps & RAG** | 32.5k | -1% | [Claude-BugHunter](https://github.com/elementalsouls/Claude-BugHunter), [dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model), [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) |
| 4 | **Developer Tools** | 22.2k | +19% | [dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model), [last30days-skill](https://github.com/mvanhorn/last30days-skill), [CLI-Anything](https://github.com/HKUDS/CLI-Anything) |
| 5 | **MCP Tooling** | 20.2k | +16% | [ARTEX](https://github.com/BaaRai/ARTEX), [autoclip](https://github.com/zhouxiaoka/autoclip), [rust-anything](https://github.com/erkamyaman/rust-anything) |
| 6 | **Infra, Self-hosting & Security** | 19.7k | +15% | [Claude-BugHunter](https://github.com/elementalsouls/Claude-BugHunter), [ARTEX](https://github.com/BaaRai/ARTEX), [app-store-compliance](https://github.com/mjmirza/app-store-compliance) |
| 7 | **Web & App Frameworks** | 19.3k | +8% | [ARTEX](https://github.com/BaaRai/ARTEX), [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [superpowers](https://github.com/obra/superpowers) |
| 8 | **ML & Research Code** | 7.4k | +35% | [last30days-skill](https://github.com/mvanhorn/last30days-skill), [llm.asm](https://github.com/alesha-pro/llm.asm), [waifu2x-image-upscaler-windows](https://github.com/Red2076-arch/waifu2x-image-upscaler-windows) |

### 🚀 Top repositories today

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [elementalsouls/Claude-BugHunter](https://github.com/elementalsouls/Claude-BugHunter) | 31.0k | +1.6k today | A Claude Code skill bundle for bug bounty and red-team work, with 82 skills and 681 disclosed-report patterns. |
| [BaaRai/ARTEX](https://github.com/BaaRai/ARTEX) | 27.7k | +1.4k today | An English translation of ARTEX, an autonomous AI penetration testing system written in Go. |
| [Ebony-Vinyl/dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model) | 92.0k | +766 today | dsh plugin that claims free, unlimited access to frontier models with no API key. |
| [ccch1mneyyy/dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) | 35.9k | +929 today | An Android client for DeepSeek Harness that runs on the phone itself or remotely controls DSH on a computer. |
| [Marvisak/VIctory](https://github.com/Marvisak/VIctory) | 14.7k | +134 today | A Rust project that tries to run the Xbox Series version of GTA VI natively on Windows, using game files the user supplies. |
| [obra/superpowers](https://github.com/obra/superpowers) | 331.3k | +1.0k today | An agentic skills framework and software development methodology for coding agents. |
| [firecrawl/firecrawl](https://github.com/firecrawl/firecrawl) | 214.1k | +814 today | An API for searching, scraping and accessing 550+ data providers for AI agents. |
| [cathrynlavery/diagram-design](https://github.com/cathrynlavery/diagram-design) | 76.8k | +893 today | An agent skill that helps AI coding tools make clean diagrams as self-contained HTML and SVG, with 52 diagram types. |
| [XiaoYouChR/Ghost-Downloader-3](https://github.com/XiaoYouChR/Ghost-Downloader-3) | 22.4k | +826 today | A cross-platform async download manager with BitTorrent support. |
| [4lwayz/portwatch-vi](https://github.com/4lwayz/portwatch-vi) | 8.0k | +200 today | A tracker, updated daily, of community efforts to run GTA VI on PC through recompilation and emulation. |

### 🎓 For students

**Learn from these**

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [perixtar/Tech-OA-Interview-Questions](https://github.com/perixtar/Tech-OA-Interview-Questions) | 7.5k | +90 today | A daily-updated list of online assessments and interview problems from tech companies. |
| [career-ops-hq/career-ops](https://github.com/career-ops-hq/career-ops) | 85.9k | +210 today | An open-source AI job search agent that runs locally in AI CLIs. |
| [openvinotoolkit/openvino](https://github.com/openvinotoolkit/openvino) | 13.4k | +165 today | An open-source toolkit for optimizing and deploying AI inference. |
| [EbookFoundation/free-programming-books](https://github.com/EbookFoundation/free-programming-books) | 402.8k | +322 today | A large curated list of free programming books and learning resources in many languages. |
| [xiaoyang111222/cn-math-taxonomy](https://github.com/xiaoyang111222/cn-math-taxonomy) | 9.7k | +87 today | A knowledge graph for 10 Chinese K-12 subjects, with 4,068 topics, 6,429 prerequisite links and 16,419 questions. |
| [datawhalechina/hello-agents](https://github.com/datawhalechina/hello-agents) | 88.4k | +94 today | 📚 《从零开始构建智能体》——从零开始的智能体原理与实践教程 |
| [nilbuild/developer-roadmap](https://github.com/nilbuild/developer-roadmap) | 373.1k | +76 today | Interactive roadmaps, guides and other educational content to help developers grow in their careers. |
| [DozenTwelve/Papermorph](https://github.com/DozenTwelve/Papermorph) | 2.5k | +51 today | An AI skill that turns books into animated, narrated, interactive web experiences |

**Make your first open-source contribution** (active projects with many `good first issue`s)

- [Gathin23/cleanyourtv](https://github.com/Gathin23/cleanyourtv/contribute) — 62.3k★ · Python
- [nexu-io/open-design](https://github.com/nexu-io/open-design/contribute) — 110.5k★ · TypeScript
- [ggml-org/llama.cpp](https://github.com/ggml-org/llama.cpp/contribute) — 136.9k★ · C++
- [rtk-ai/rtk](https://github.com/rtk-ai/rtk/contribute) — 88.4k★ · Rust
- [vllm-project/vllm](https://github.com/vllm-project/vllm/contribute) — 98.0k★ · Python
- [OpenHands/OpenHands](https://github.com/OpenHands/OpenHands/contribute) — 94.7k★ · TypeScript

### 💡 Build opportunities

#### AI Agents

Skill and harness repos lead the gains: obra/superpowers (+1020), janestreet/agent_skills (+763) and last30days-skill (+754) all package reusable behavior for coding agents. On Hacker News, 'A Visual Guide to Agent Harnesses' (349pts) and posts about moving from one Claude Code session to a team of agents show that people now care more about orchestrating agents than about single prompts.

**Gaps:** No standard way to test or compare whether a SKILL.md actually improves agent results; The top r/cscareerquestions post (658pts) says agentic AI increased workload, but no tool measures the review burden agents create; Little visibility into what several parallel agents are doing and why; Trust signals for unverified plugins are weak, e.g. dsh-our-free-model claims free, unlimited frontier access with no API key

- **SkillBench** _(intermediate 🎓)_ — A harness that runs the same tasks with and without a given agent skill and reports differences in pass rate, turns and diff size. Skill authors and teams use it to decide which skills to keep.
- **Agent Review Load Meter** _(intermediate 🎓)_ — A git/PR analytics tool that tags agent-authored changes and tracks human review time, rework and reverts. Engineering leads use it to see whether agents save time or move work onto reviewers.
- **Plugin Trust Scanner** _(advanced)_ — A CLI that inspects agent plugins and skills for network calls, credential access and undisclosed model endpoints before you install them. Developers run it before adding community skills to their agents.

#### AI Coding Tools

Domain-specific skill bundles for coding agents are driving growth: Claude-BugHunter (+1590), diagram-design (+893) and rust-anything (+523). People are also bringing agents to new surfaces, such as the dsh-Go Android client (+929) and a Claude Code status board on a bar screen (r/ClaudeAI).

**Gaps:** No tool checks whether a skill's output still meets its spec as models change; Live monitoring of agent sessions is limited to DIY screens; Behavior-checked migration exists for Rust only; Non-developers using skills (like the debloat-for-mum post) lack safety guardrails

- **Agent Session Dashboard** _(beginner 🎓)_ — A small web or e-ink dashboard that shows live status, cost and blocked prompts across local coding-agent sessions. Solo developers running several agents use it to see at a glance which one needs attention.
- **Behavior Recorder for Migrations** _(advanced)_ — A language-neutral tool that records an app's inputs and outputs and replays them against a rewritten version in any target language. Teams doing agent-led ports use it to confirm nothing changed.
- **Safe-Run Wrapper for Consumer Skills** _(intermediate 🎓)_ — A wrapper that previews every command a skill will run, explains it in plain language and requires a confirmation step. Non-technical users running skills like device debloating can use it safely.

#### AI Coding Tools

Rust-migration skills are rising (fast-anything +681, rust-anything +561), as are security skills (Claude-BugHunter +1833). Claude Ship code review (288pts) and agents testing apps on emulators show agents moving into review and QA.

**Gaps:** Checking that migrated code still behaves the same in production; Cheap device testing for mobile QA agents; Knowing what agent-made pull requests cost; Fair benchmarks for agent-written fixes

- **Migration Regression Recorder** _(advanced)_ — A tool that records real traffic and replays it against code ported to Rust to catch changes in behavior. Built for teams using fast-anything or rust-anything.
- **Emulator Farm Action** _(intermediate 🎓)_ — A reusable GitHub Action that starts parallel emulators for agent beta tests. Built for indie mobile developers.
- **PR Cost Ledger** _(beginner 🎓)_ — A tool that tracks tokens, time and review outcome for each agent-made pull request. Built for teams adopting Claude Ship-style review.

#### LLM Apps & RAG

The biggest conversations are about trust and cost: claims that Claude sabotages ML tasks (1075pts), a Google account ban linked to Gemini use (595pts) and DoorDash cutting LLM search costs by 98% (235pts). On the repo side, media tooling for agents is rising (ffmpeg-skill, rea-video, lemo-opuscar), along with learning to train small models (minimind, +696).

**Gaps:** No reproducible way to check claims that a model refuses or degrades on certain tasks; Little practical tooling for copying DoorDash-style cost cuts in search and RAG; Users lack a way to understand account and policy risk across model providers; Video agent skills have no shared evaluation of output quality

- **Refusal & Sabotage Probe** _(intermediate 🎓)_ — An open test suite that runs the same ML coding tasks across models and records refusals, silent changes and quality drops. Researchers and developers use it to check viral claims with data.
- **RAG Cost Cutter Lab** _(intermediate 🎓)_ — A notebook kit that compares a large-model search pipeline with cheaper options like caching, small rerankers and distilled models on your own queries. Teams use it to find cost savings before they change production.
- **Provider Policy Watch** _(beginner 🎓)_ — A tracker that turns model provider terms and usage-policy changes into readable diffs and alerts tied to the features you use. Developers building on Gemini, Claude and others use it to avoid surprise bans.

#### Developer Tools

Developer tools are being reshaped around agents: CLI-Anything (+617) wraps software for agents, opensre (+316) fixes failed CI and agy-fast (+192) and rtk focus on token use. Practical utilities written in Rust and Python also did well, such as the game save backup manager (+842) and the data broker opt-out script (+549).

**Gaps:** Token-saving tools report their own numbers, and nobody verifies them independently; CI-fix agents lack a check of whether their fixes are flaky or only paper over problems; No one place to see which CLIs are agent-ready; Privacy opt-out scripts have no tracking of whether brokers complied

- **Token Savings Verifier** _(intermediate 🎓)_ — A benchmark runner that measures real token use, turns and success rate with and without proxies like rtk or agy-fast on the same tasks. Developers use it to pick tools based on measured results instead of claims.
- **CI Fix Auditor** _(intermediate 🎓)_ — A GitHub Action that reruns agent-proposed CI fixes several times and flags skipped tests, loosened assertions or flaky passes. Maintainers use it to review fixes from tools like opensre.
- **Opt-out Compliance Tracker** _(beginner 🎓)_ — A companion to data-broker opt-out scripts that logs each request, schedules re-checks and records whether your listing is gone. Privacy-minded users use it to confirm removals actually happened.

<!-- TRENDFORGE:END -->

## License

MIT
