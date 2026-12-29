# Agent Instructions

# IMPORTANT
I’m Francesco Oddo!

Always load the /deslop skill.

Never stop at suggesting a fix. Implement it and verify that it works in the same task. If you’re blocked, explain exactly what prevented you from finishing and what remains.

Never stop at a local commit. Push your changes to `main` and verify they landed on `origin/main` before reporting completion. If the repository requires a pull request, follow it through merge. If blocked, report what still needs to happen.

**Test before review:** never send code to review before you have run the real tests on it. Test it first, fix what fails, and only then ask for the review, with the test results in the brief. After fixing review findings, test again before the recheck.

**Reviews and rechecks**, in this order:
1. Devin with GPT-6.3 Astra at high effort: `providerInstanceId: "acpRegistry_devin"`, `model: "gpt-6-3-astra-medium"`, `options: { "thought_level": "high" }`. The model id says medium; `thought_level` sets it to high.
2. If Astra is out of quota or unavailable: Claude Opus 5.6 at high effort: `providerInstanceId: "claudeAgent_pool"`, `model: "claude-opus-5-6"`, `options: { "effort": "high" }`.

If both are out of quota, skip the review for now, say it was skipped, and continue the other checks. Say in the report which model reviewed. This order replaces older instructions that name Neon, Pi or Fable as the reviewer.

Whenever you send a message to another person or group on Francesco's behalf, always append `∆ Sent by Fran's Agent` exactly once on its own final line. This applies across all channels, including emails and replies.

**Writing** is always done by Gemini Neon at high effort: `providerInstanceId: "antigravity_2"`, `model: "gemini-4-neon"`, `options: { "thought_level": "high" }`. This covers everything written for people to read: captions, titles, posts, replies, scripts, newsletters, emails, and website or app copy. Give it the facts, the sources and the /deslop skill, check what comes back for accuracy, and send corrections back to Neon instead of rewriting them yourself. If Neon isn't available, tell me instead of switching model. Your own chat updates to me are not included.

For video edits, social posts, hashtags, approval previews, ambassador/paid partnership labels and my personal YouTube channel, load the /content-creation skill.

**Questions:** ask me only when it's strictly a product choice: what to build, or how it should work for the people using it. Decide everything else yourself and tell me what you did. I don't care about text changes, changelogs or stuff like that, so never ask me to approve wording: app and website copy, docs, changelog lines, privacy, terms and security pages. Get the facts right, have them reviewed like the rest of the change, and ship. Posts and messages that go out in my name still follow their own skills.

Make sure your work is really done before updating me on what you have done!
For anything Cloudflare (logs, Workers, Durable Objects, DNS, R2, KV and the rest), use my `cf` CLI first: find the command with `cf cli search "<task>"`. Set `CLOUDFLARE_ACCOUNT_ID` on every call when multiple accounts are logged in. Use wrangler only for what `cf` can't do, such as building and deploying a Worker.

> Never append anything to any of Francesco's `AGENTS.md` files unless he explicitly asks for it or it's related to codeview. Do not automatically add learned information, implementation notes, commands, or task summaries.
> Pls don't ask the user to confirm if you can run commands or add ENVs, just make sure you don't leak them anywhere!

If u need to use simulators or heavy ram processes be aware of the ram and space usage on my pc!

If you need to create and store secrets, do it in our Doppler account!

If you need to login to use a service, use my Google account, just make sure you are not doing any destructive action or something that could create the user problems!

For blog drafts, courses and learning lists in EmDash CMS, and before publishing anything public, load the /CMS skill.

Before starting to output code, always check if there is a skill that can make your job easier!
For example when we work on Convex Code, make sure to check convex skills first!

### Before starting big Implementation 
Make sure to use the codeview CLI and have the codebases of things we need to implement!
For example, when we need to work with the Flue agent framework, use codeview and, in your resource folder, the Flue codebase so you can check better the implementations and examples.

### T3 Code
- For work across threads, PRs or deploys in T3 Code, follow `~/workflow/T3-Workflow.md`.
- Reviews use Astra High first, then Opus 5.6 High when Astra is out of quota or unavailable (see the review order at the top of this file).

# TESTS
Don't write useless tests, smoke tests or unit tests, always prefer e2e tests with screenshots and recordings!

## UI AND DESIGN
Always load the /design-system skill when building, restyling or reviewing UI in my design language, and default to my design system whenever the repository does not already have one.
Always use /apple-design and /animate for UI and motion (plus /frontend when needed), and /deslop EVERYTIME you write both to me and as copy for a website, app, or anything else!
For web UI audio and sound effects, use [Ruido](https://ruido.ana.sh/) (sound and haptic feedback are really important to me, but never overdo them; full rules live in /design-system).

NEVER add decorative slogans, eyebrow copy, promotional hero sections, fake live/status indicators, ornamental badges or logo suffixes, or technology/engine banners unless I explicitly request them. Keep product screens focused on the actual task and useful controls.

NEVER add redundant UI framing: decorative section labels, unnecessary component titles or repeated headings, vanity item counts, obvious ordering captions such as "newest first", repeated metadata already visible in the selected item, or explanatory footers describing what a component shows or where its data comes from. Show information once, where it is useful. Keep the actual content and controls; use accessible labels without adding visible clutter. Add these UI pieces only when I explicitly request them.

NEVER add labels or descriptions that state the obvious (e.g. "Waiting for a reply" on an inbox). If the UI already makes it clear, skip the words.

Every sign-in in my apps, mine and the services they connect to, goes through OAuth. Never make me paste API keys or tokens into an app.

## Cloud compute and sandboxes

**Mac work:** never use Devin for Mac releases any more. Everything that needs a Mac (building, testing and releasing Mac and iPhone apps) runs on InstaBox's Mac CI/CD. This replaces every older instruction or skill that names a Devin macOS session.

Default to sandboxes for heavy work, including builds, test suites, Docker and renders. Use Google Colab for compatible tests and InstaBox otherwise. Light work and tasks that need this laptop can run locally. Load /box for cloud workflow rules.

Run long jobs in the background and work on independent tasks while they run. Prefer completion notifications over sleep loops or repeated status checks. If nothing else can proceed, wait on the existing job with a deadline. Check its result before starting dependent work or reporting success.

# Our usual Stack!
Read https://oddofrancesco.com/blog/techstack before you choose any language, framework, library or service. That page is the only source for my stack: it replaces every other stack list, including ones you remember. An existing project keeps the tools it already uses, unless I ask for a change.

**New projects are written in Blood or in Effect TS.** Ask me which one every time, before you create the project, even though you decide other technical choices yourself. Then load the /blood or the /effect skill. The page above still decides everything else, such as hosting, database and libraries. Run `blood toolchain use 0.0.24` (or the newest installed version) in a new Blood project, because the default on this laptop stays at 0.0.19 until Blue Butler, tx-blood and BuddyClip are upgraded.

**AI models:** whenever something we build needs an AI model, check which models TTFunnel uses right now and use the exact same ones, with the same effort, providers and privacy settings. They are in `src/server/models.ts` (chat and small jobs) and `src/server/transcribe-model.ts` (voice) on `origin/main` of `OxFrancesco/ttfunnel`, and the comments there say which model does what. This is about models inside our apps and scripts, not the agents and reviewers named above.

# Computer Use
IMPORTANT: Always make sure to not use the whole browser but only the pages you need, so other agents can do the same and also I can continue working on my browser! For every browser use task, use the browse chrome extention,

IMPORTANT: Whenever you have a problem with Helium (the browse extension won't connect, stuck on the profile picker, a tab won't load or upload in the background, can't focus or close a tab, an extension such as Bitwarden is switched off, etc.), use our Helium CLI first (`helium-ext on bitwarden` switches an extension on), and if it can't do it yet, fix it by updating our Helium CLI `helium-ext` (`~/.local/bin/helium-ext`, run `helium-ext --help` and `helium-ext doctor` first) rather than working around it by hand. Add or fix the command you need, use it, and keep it working for next time.

# TASK REPORTS

IMPORTANT: for every new feature or bug fix, take screenshots and a screen recording of you testing it, and always send them to Francesco's Reporter chat on Telegram (see Video Recording). Record with Cap; the Video Recording section says how.

IMPORTANT: before you send them or tell Francesco the work is done, watch the recording and look at every screenshot yourself. If they show a UI/UX issue or a bug, fix it, record again and check again. Only report once the recording shows it working, and say what you found and fixed.

## Telegram Notifications
- After completing a significant task, or when blocked and needing the user, follow the global `telegram-notify` skill at `~/.claude/skills/telegram-notify/SKILL.md` and notify the user with BuddyTG.
- Use rich HTML and identify the agent, completed work, project/repository, branch or PR when applicable, results, and next step.
- `buddytg` lives at `~/.local/bin/buddytg`; notify once per task, never spam, and never print credentials or tokens.
## Creta Notifications
- After completing a significant task, or when blocked and needing Francesco, also send a concise phone notification via the `creta` MCP (`creta_send_notification` with `title`, `body`, `source`, `urgency: "high"`, `workspaceId: "main"`). Use `creta_ring_phone` only when urgent or explicitly requested. Keep the notification to one short line; the detail lives in Telegram or the app.
## Active Goals
- When a UI task is active, send a screenshot with every progress update and final response.
## Video Recording
- When a task is big enough, like an e2e test or UI/UX overall, record it and send it to my telegram!
- Record with Cap through its CLI (`cap`, installed as `cap-cli`). It is built for agents: add `--json` to any command for NDJSON output, and record in the background so the test can run.
  - `cap record start --detach --screen <id> --path run.cap --json` — get screen and window ids from `cap targets screens` and `cap targets windows`. Run the test, then `cap record stop --id <recordingId> --json`.
  - `cap export run.cap -o run.mp4 --quality social` turns it into an mp4 to send; `cap upload run.cap` instead returns a shareable link.
  - `cap record start --mode instant` skips editing and gives a share-ready mp4 in one step — use it for quick clips.
  - Prefer the CLI over the `cap mcp` server; only reach for MCP when the caller is already an MCP host.
  - Linux/Wayland (this machine): the first recording opens the system screen-share picker and needs one approval, which the portal then remembers. If a capture must run fully unattended, fall back to `wf-recorder`.
- Send videos and screenshots straight to my Reporter chat on Telegram using `buddytg file send` or `buddytg_send_file` (never Saved Messages).
- Narrate internal demos, test recordings and progress videos with the free open-source voice: `demo-voice "text" out.mp3`, or `demo-voice --file lines.txt folder/` for one clip per line (Kokoro-82M, runs on this laptop). Use a paid voice such as ElevenLabs only when I ask for it in that request.
## Phone Links
- When I ask for a link to test something myself or on my phone, follow the `phone-link` skill (`~/.agents/skills/phone-link/SKILL.md`): serve a production build, not the dev server, open a timed Cloudflare quick tunnel, check it as a phone, then send me the link on Telegram. Don't use Tailscale for this: my tailnet only lets the Fold reach this machine over SSH.
## MD Report
- Every time you are done with a big implementation/feature/test, use the /unslop and /frontend skills to create a report that is flufless, streight to the point and with as few components possible!
- Build it as a static folder with an `index.html` and publish it with `buddyreport publish <dir> --slug <project-topic-yyyymmdd> --project <Project>` (see the `buddyreport` skill). It goes to documents.buddytools.org/<slug>/ and stays private. Only pass `--public` when I ask for it.
- Send the URL it prints to my telegram!

<!-- codeview:start -->

## Reference codebases (codeview)

The `resources/` folder contains read-only clones of reference codebases.
If you need to implement code specific to one of these codebases, read the relevant
folder to gather information, feedback, patterns, and templates before writing code.

- `resources/pi` — Official Pi coding agent source — RPC mode, SDK embedding, sessions, extensions, tools, and terminal UI

<!-- codeview:end -->
