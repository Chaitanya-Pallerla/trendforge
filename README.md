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
## TrendForge daily report — 2026-12-08

_760 repositories and 94 discussions analyzed from api, hackernews, search, trending-daily, trending-weekly._

### 🔥 Trending technologies

| # | Topic | Momentum | Change (7d) | Leading repos |
|---|---|---|---|---|
| 1 | **AI Agents** | 45.3k | +35% | [orca](https://github.com/stablyai/orca), [FreeHand](https://github.com/microsoft/FreeHand), [awesome-design-md](https://github.com/VoltAgent/awesome-design-md) |
| 2 | **AI Coding Tools** | 44.2k | +34% | [orca](https://github.com/stablyai/orca), [FreeHand](https://github.com/microsoft/FreeHand), [awesome-design-md](https://github.com/VoltAgent/awesome-design-md) |
| 3 | **LLM Apps & RAG** | 42.0k | +30% | [orca](https://github.com/stablyai/orca), [FreeHand](https://github.com/microsoft/FreeHand), [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) |
| 4 | **Developer Tools** | 30.8k | +39% | [orca](https://github.com/stablyai/orca), [FreeHand](https://github.com/microsoft/FreeHand), [dsh-our-free-model](https://github.com/Ebony-Vinyl/dsh-our-free-model) |
| 5 | **MCP Tooling** | 19.7k | -2% | [ARTEX](https://github.com/BaaRai/ARTEX), [autoclip](https://github.com/zhouxiaoka/autoclip), [rust-anything](https://github.com/erkamyaman/rust-anything) |
| 6 | **Web & App Frameworks** | 17.5k | -10% | [ARTEX](https://github.com/BaaRai/ARTEX), [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [openui](https://github.com/thesysdev/openui) |
| 7 | **Infra, Self-hosting & Security** | 14.6k | -26% | [ARTEX](https://github.com/BaaRai/ARTEX), [Claude-BugHunter](https://github.com/elementalsouls/Claude-BugHunter), [cleanyourtv](https://github.com/Gathin23/cleanyourtv) |
| 8 | **Local Inference** | 10.4k | +48% | [Strata](https://github.com/Niko1221/Strata), [magnitude](https://github.com/magnitudedev/magnitude), [basalt](https://github.com/jesdga95/basalt) |

### 🚀 Top repositories today

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [stablyai/orca](https://github.com/stablyai/orca) | 164.2k | +4.8k today | A tool for running a fleet of coding agents such as Claude Code and Codex on your own subscription. |
| [microsoft/FreeHand](https://github.com/microsoft/FreeHand) | 6.4k | +3.5k today | An agent harness that leaves the decisions to the model: one bash tool, a ~200-word prompt, a context the model manages itself, and a met… |
| [Niko1221/Strata](https://github.com/Niko1221/Strata) | 56.6k | +2.9k today | Big AI models on any consumer hardware: one-click install for Windows / Linux / Mac. Strata inference engine supports all Intel, AMD, Nvi… |
| [VoltAgent/awesome-design-md](https://github.com/VoltAgent/awesome-design-md) | 137.0k | +1.6k today | A collection of DESIGN.md files analysis by popular brand design systems. Drop one into your project and let coding agents generate a mat… |
| [BaaRai/ARTEX](https://github.com/BaaRai/ARTEX) | 34.3k | +1.2k today | An English translation of ARTEX, an autonomous AI penetration testing system written in Go. |
| [ccch1mneyyy/dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) | 40.4k | +1.1k today | An Android client for DeepSeek Harness that runs on the phone itself or remotely controls DSH on a computer. |
| [elementalsouls/Claude-BugHunter](https://github.com/elementalsouls/Claude-BugHunter) | 36.5k | +730 today | A Claude Code skill bundle for bug bounty and red-team work, with 82 skills and 681 disclosed-report patterns. |
| [thesysdev/openui](https://github.com/thesysdev/openui) | 20.9k | +1.3k today | The Open Standard for Generative UI |
| [obra/superpowers](https://github.com/obra/superpowers) | 334.6k | +961 today | An agentic skills framework and software development methodology for coding agents. |
| [ersinkoc/phonebox](https://github.com/ersinkoc/phonebox) | 13.8k | +1.1k today | Turns an old Android phone into a desk panel and touch control deck for Windows, Linux and macOS, with 124 widgets. |

### 🎓 For students

**Learn from these**

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [VoltAgent/awesome-design-md](https://github.com/VoltAgent/awesome-design-md) | 137.0k | +1.6k today | A collection of DESIGN.md files analysis by popular brand design systems. Drop one into your project and let coding agents generate a mat… |
| [career-ops-hq/career-ops](https://github.com/career-ops-hq/career-ops) | 87.3k | +563 today | An open-source AI job search agent that runs locally in AI CLIs. |
| [datawhalechina/hello-agents](https://github.com/datawhalechina/hello-agents) | 89.3k | +309 today | 📚 《从零开始构建智能体》——从零开始的智能体原理与实践教程 |
| [EbookFoundation/free-programming-books](https://github.com/EbookFoundation/free-programming-books) | 403.4k | +134 today | A large curated list of free programming books and learning resources in many languages. |
| [amitshekhariitbhu/forward-deployed-engineer-roadmap](https://github.com/amitshekhariitbhu/forward-deployed-engineer-roadmap) | 1.3k | +98 today | Forward Deployed Engineer Roadmap - A step-by-step roadmap to become a Forward Deployed Engineer (FDE) in AI, with a blog for every topic. |
| [xiaoyang111222/cn-math-taxonomy](https://github.com/xiaoyang111222/cn-math-taxonomy) | 10.2k | +172 today | A knowledge graph for 10 Chinese K-12 subjects, with 4,068 topics, 6,429 prerequisite links and 16,419 questions. |
| [croffasia/itsaplan](https://github.com/croffasia/itsaplan) | 3.2k | +320 today | ⭐️⭐️⭐️ Open-source, self-hosted alternative to Linear and Plane. Project management and issue tracking where teams and AI agents work sid… |
| [practical-tutorials/project-based-learning](https://github.com/practical-tutorials/project-based-learning) | 291.2k | +87 today | Curated list of project-based tutorials |

**Make your first open-source contribution** (active projects with many `good first issue`s)

- [Gathin23/cleanyourtv](https://github.com/Gathin23/cleanyourtv/contribute) — 63.8k★ · Python
- [ggml-org/llama.cpp](https://github.com/ggml-org/llama.cpp/contribute) — 138.1k★ · C++
- [nexu-io/open-design](https://github.com/nexu-io/open-design/contribute) — 111.5k★ · TypeScript
- [rtk-ai/rtk](https://github.com/rtk-ai/rtk/contribute) — 89.1k★ · Rust
- [vllm-project/vllm](https://github.com/vllm-project/vllm/contribute) — 98.4k★ · Python
- [OpenHands/OpenHands](https://github.com/OpenHands/OpenHands/contribute) — 95.1k★ · TypeScript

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
