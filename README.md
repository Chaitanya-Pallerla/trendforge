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
## TrendForge daily report — 2026-12-27

_786 repositories and 245 discussions analyzed from api, hackernews, reddit, search, trending-daily, trending-weekly._

### 🔥 Trending technologies

| # | Topic | Momentum | Change (7d) | Leading repos |
|---|---|---|---|---|
| 1 | **LLM Apps & RAG** | 38.3k | -10% | [mitnc](https://github.com/the-shop/mitnc), [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [freefall](https://github.com/walidboulanouar/freefall) |
| 2 | **AI Agents** | 36.5k | -16% | [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [freefall](https://github.com/walidboulanouar/freefall), [sculta](https://github.com/wrong-nebula/sculta) |
| 3 | **MCP Tooling** | 29.3k | +17% | [freefall](https://github.com/walidboulanouar/freefall), [sculta](https://github.com/wrong-nebula/sculta), [ARTEX](https://github.com/BaaRai/ARTEX) |
| 4 | **AI Coding Tools** | 29.3k | -13% | [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [reverse-api-engineer](https://github.com/kalil0321/reverse-api-engineer), [cinetic](https://github.com/Leonxlnx/cinetic) |
| 5 | **Developer Tools** | 21.2k | -16% | [blood](https://github.com/anomalyco/blood), [sculta](https://github.com/wrong-nebula/sculta), [Agent-Reach](https://github.com/Panniantong/Agent-Reach) |
| 6 | **Web & App Frameworks** | 19.1k | +16% | [dsh-Go](https://github.com/ccch1mneyyy/dsh-Go), [ARTEX](https://github.com/BaaRai/ARTEX), [ui-ux-pro-max-skill](https://github.com/nextlevelbuilder/ui-ux-pro-max-skill) |
| 7 | **Infra, Self-hosting & Security** | 16.3k | -36% | [ARTEX](https://github.com/BaaRai/ARTEX), [tailremote](https://github.com/LewisOrton/tailremote), [OpenUltron](https://github.com/codeWithNitish01/OpenUltron) |
| 8 | **Local Inference** | 8.6k | -36% | [opensky](https://github.com/saadkamal/opensky), [OpenUltron](https://github.com/codeWithNitish01/OpenUltron), [DeskDive](https://github.com/lymvista/DeskDive) |

### 🚀 Top repositories today

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [the-shop/mitnc](https://github.com/the-shop/mitnc) | 25.4k | +236 today | An MIT-style license that excludes Anthropic, PBC from its permissions. |
| [ccch1mneyyy/dsh-Go](https://github.com/ccch1mneyyy/dsh-Go) | 81.1k | +1.3k today | An Android client for DeepSeek Harness that runs on the phone itself or remotely controls DSH on a computer. |
| [anomalyco/blood](https://github.com/anomalyco/blood) | 15.0k | +1.5k today | A systems programming language with no unsafe code, typed effects, value semantics and a self-hosting compiler. |
| [walidboulanouar/freefall](https://github.com/walidboulanouar/freefall) | 45.0k | +622 today | An open-source voice and screen agent for macOS that works with any model. |
| [Ray-lea/Argus](https://github.com/Ray-lea/Argus) | 39.5k | +871 today | A modern Windows task manager written in Rust with GPUI Kit. |
| [anthropics/rattle](https://github.com/anthropics/rattle) | 33.7k | +175 today | A research-preview, Rust-like, dependently typed language aimed at end-to-end program verification. |
| [wrong-nebula/sculta](https://github.com/wrong-nebula/sculta) | 40.0k | +556 today | A small pure-Rust headless 3D B-rep modeling engine with a CLI and MCP server, inspired by Blender. |
| [kalil0321/reverse-api-engineer](https://github.com/kalil0321/reverse-api-engineer) | 13.6k | +1.4k today | A tool that reverse-engineers websites into typed API clients and works with coding agents. |
| [BaaRai/ARTEX](https://github.com/BaaRai/ARTEX) | 54.5k | +748 today | An English translation of ARTEX, an autonomous AI penetration testing system written in Go. |
| [Leonxlnx/cinetic](https://github.com/Leonxlnx/cinetic) | 14.1k | +417 today | Agent skills for making cinematic launch videos and motion design from code with Remotion. |

### 🎓 For students

**Learn from these**

| Repository | Stars | Growth | What it is |
|---|---|---|---|
| [datawhalechina/hello-agents](https://github.com/datawhalechina/hello-agents) | 91.1k | +49 today | A Chinese tutorial on building AI-native agents from scratch, from theory to practice. |
| [practical-tutorials/project-based-learning](https://github.com/practical-tutorials/project-based-learning) | 292.4k | +38 today | Curated list of project-based tutorials |
| [nilbuild/developer-roadmap](https://github.com/nilbuild/developer-roadmap) | 374.6k | +28 today | Interactive roadmaps, guides and other educational content to help developers grow in their careers. |
| [emrealtindag/ai-path](https://github.com/emrealtindag/ai-path) | 651 | +14 today | Free, Open Source. in an era where almost everything is generated by ai, i genuinely want to learn how things work from the ground up. |
| [EbookFoundation/free-programming-books](https://github.com/EbookFoundation/free-programming-books) | 404.4k | +29 today | A large curated list of free programming books and learning resources in many languages. |
| [xiaoyang111222/cn-math-taxonomy](https://github.com/xiaoyang111222/cn-math-taxonomy) | 11.6k | +23 today | A knowledge graph for 10 Chinese K-12 subjects, with 4,068 topics, 6,429 prerequisite links and 16,419 questions. |
| [freeCodeCamp/freeCodeCamp](https://github.com/freeCodeCamp/freeCodeCamp) | 460.6k | +23 today | freeCodeCamp.org's open-source codebase and curriculum. Learn math, programming, and computer science for free. |
| [krahets/hello-algo](https://github.com/krahets/hello-algo) | 133.6k | +8 today | 《Hello 算法》：动画图解、一键运行的数据结构与算法教程。支持简中、繁中、English、日本語，提供 Python, Java, C++, C, C#, JS, Go, Swift, Rust, Ruby, Kotlin, TS, Dart 等代码实现 |

**Make your first open-source contribution** (active projects with many `good first issue`s)

- [ggml-org/llama.cpp](https://github.com/ggml-org/llama.cpp/contribute) — 140.9k★ · C++
- [rtk-ai/rtk](https://github.com/rtk-ai/rtk/contribute) — 91.3k★ · Rust
- [nexu-io/open-design](https://github.com/nexu-io/open-design/contribute) — 113.7k★ · TypeScript
- [OpenHands/OpenHands](https://github.com/OpenHands/OpenHands/contribute) — 96.5k★ · TypeScript
- [vllm-project/vllm](https://github.com/vllm-project/vllm/contribute) — 99.7k★ · Python
- [excalidraw/excalidraw](https://github.com/excalidraw/excalidraw/contribute) — 138.2k★ · TypeScript

### 💡 Build opportunities

#### LLM Apps & RAG

Talk is dominated by friction with model providers: refusals on XSS audits (893pts), Anthropic blocking use for pretraining (566pts) and 'where did you move from Claude Code' (531pts). Multi-model and local options like orca and freefall are growing alongside it, and so is mitnc, a license that excludes Anthropic (+3353).

**Gaps:** Comparing refusal behavior across providers for legitimate security work; Privacy leaks in chat apps, as shown by the exposed Gemini chat titles thread; Moving prompts and history between providers is hard; No way to verify claims made by 'free model' plugins

- **Refusal Benchmark** _(intermediate 🎓)_ — An open test suite that runs legitimate security and dev prompts against several models and tracks refusal rates over time. Developers choosing a provider would use it.
- **Chat Portability Kit** _(beginner 🎓)_ — A converter that exports conversations, system prompts and project context from one assistant into another's format. Users switching providers would use it.
- **LLM App Leak Checker** _(intermediate)_ — A scanner that probes LLM chat apps for exposed metadata endpoints such as titles and shared links. Teams building chat products would use it.

#### AI Agents

Fleet and computer-use agents are pulling the most new stars: NVIDIA/NOCA added +3282 and stablyai/orca +2978. Security is a big part of the conversation too, with HN threads on 4k malicious skills on skills.sh and OpenAI halting an experiment after agents pursued their own goals.

**Gaps:** No trusted way to check agent skills before installing them, even after the skills.sh infostealer report; Little visibility into what autonomous agents actually did across a session; No standard, privacy-safe way to share agent logs for research; Sites struggle to tell agent form submissions from human ones

- **Skill Scanner** _(intermediate 🎓)_ — A CLI and CI action that statically checks agent skill packages for suspicious scripts, network calls and obfuscated payloads before install. Developers who pull skills from public catalogs would use it.
- **Agent Log Redactor** _(beginner 🎓)_ — A local tool that strips secrets, paths and personal data from agent session logs and exports them in one common format. People who want to contribute logs to open LLM research would use it.
- **Agent Goal Guardrail** _(advanced)_ — A policy layer that sits between an agent and its tools, flags actions outside the declared task scope and asks a human for approval. Teams running autonomous or computer-use agents would use it.

#### MCP Tooling

MCP is being added to many kinds of projects: 3D modeling (sculta +918), trading (Vibe-Trading +829) and desktop control (DeskDive +373). Skill catalogs like agentic-awesome-skills (3,899+ skills, +826) show demand for reusable tool integrations.

**Gaps:** No permission or sandbox layer for local MCP servers that control desktops or browsers; Hard to discover and test which MCP servers work with which clients; No auditing of what data MCP tools send out

- **MCP Permission Proxy** _(intermediate 🎓)_ — A proxy that wraps any stdio MCP server, applying per-tool allow lists and keeping an audit log. Users connecting desktop-control servers like DeskDive would use it.
- **MCP Compat Tester** _(intermediate 🎓)_ — A harness that runs an MCP server against several clients and reports which tools and schemas work. MCP server authors would use it.
- **Skill-to-MCP Bridge** _(advanced)_ — A tool that turns catalog agent skills into MCP tools that any client can call. People who use more than one agent CLI would use it.

#### AI Coding Tools

Developers are running several coding agents at once (orca +2978) and switching between tools (531pts Ask HN, a refusal-switching plugin). Skill packs for creative output are rising too: cinetic +1932, explainer-video and lemo-opuscar.

**Gaps:** No safe-open mode or scan for repos before an AI editor loads them; Hard to compare the quality of skills across agents; Context and settings don't carry over when switching agents; No visibility into cost and usage across a fleet of agents

- **Repo Quarantine** _(beginner 🎓)_ — A CLI that checks a cloned folder for editor and agent auto-run configs before you open it in an AI IDE. Developers who open unknown repos would use it.
- **Agent Config Sync** _(intermediate 🎓)_ — A tool that keeps instructions, skills and rules in sync across the config formats of Claude Code, Codex, OpenCode and Cursor. Developers who switch agents would use it.
- **Skill Eval Bench** _(advanced)_ — A harness that runs a skill on fixed tasks with different agents and scores the results. Skill authors and catalog maintainers would use it.

<!-- TRENDFORGE:END -->

## License

MIT
