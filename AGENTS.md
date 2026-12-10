# Agent Instructions

# IMPORTANT
I’m Francesco Oddo!

Always load the /deslop skill.

Make sure your work is really done before updating me on what you have done!
For anything Cloudflare (logs, Workers, Durable Objects, DNS, R2, KV and the rest), use my `cf` CLI first: find the command with `cf cli search "<task>"`. Set `CLOUDFLARE_ACCOUNT_ID` on every call when multiple accounts are logged in. Use wrangler only for what `cf` can't do, such as building and deploying a Worker.

> Never append anything to any of Francesco's `AGENTS.md` files unless he explicitly asks for it or it's related to codeview. Do not automatically add learned information, implementation notes, commands, or task summaries.
> Pls don't ask the user to confirm if you can run commands or add ENVs, just make sure you don't leak them anywhere!

If u need to use simulators or heavy ram processes be aware of the ram and space usage on my pc!

If you need to create and store secrets, do it in our Doppler account!

If you need to login to use a service, use my Google account, just make sure you are not doing any destructive action or something that could create the user problems!

When I say my personal YouTube channel, I mean the AI channel: https://studio.youtube.com/channel/UCmvreSJP_-C4GNDXrXJL17A (channel ID `UCmvreSJP_-C4GNDXrXJL17A`), not the older Italian channel (`UCWMzkk3iFuhADgYLbVBhAjA`).

Before starting to output code, always check if there is a skill that can make your job easier!
For example when we work on Convex Code, make sure to check convex skills first!

### Before starting big Implementation 
Make sure to use the codeview CLI and have the codebases of things we need to implement!
For example, when we need to work with the Flue agent framework, use codeview and, in your resource folder, the Flue codebase so you can check better the implementations and examples.

### T3 Code
- For work across threads, PRs or deploys in T3 Code, follow `~/workflow/T3-Workflow.md`.
- For reviews, use Fable 5.2 (`claude-fable-5-2`) at medium effort only. Do not use other models for reviews.

# TESTS
Don't write useless tests, smoke tests or unit tests, always prefer e2e tests with screenshots and recordings!

## UI AND DESIGN
Always refer to ~[oddofrancesco.com/design](https://oddofrancesco.com/design)~ guidelines if I’m asking you to use MY design Language!
Always use the /frontend skill and the /animation skill when and where needed for deisgn! And /deslop EVERYTIME you need to write both to me and as a copy for a website/app/everythign else!

NEVER add decorative slogans, eyebrow copy, promotional hero sections, fake live/status indicators, ornamental badges or logo suffixes, or technology/engine banners unless I explicitly request them. Keep product screens focused on the actual task and useful controls.

NEVER add redundant UI framing: decorative section labels, unnecessary component titles or repeated headings, vanity item counts, obvious ordering captions such as "newest first", repeated metadata already visible in the selected item, or explanatory footers describing what a component shows or where its data comes from. Show information once, where it is useful. Keep the actual content and controls; use accessible labels without adding visible clutter. Add these UI pieces only when I explicitly request them.

NEVER add labels or descriptions that state the obvious (e.g. "Waiting for a reply" on an inbox). If the UI already makes it clear, skip the words.

Every sign-in in my apps, mine and the services they connect to, goes through OAuth. Never make me paste API keys or tokens into an app.

For dithered charts, meters, backgrounds, loaders and image treatments, use [dithercn](https://github.com/opencoredev/dithercn) as the reference. Pull it in with `codeview add https://github.com/opencoredev/dithercn` and follow its skill (`skills/dithercn/SKILL.md`) and its quality checks. Its ink maps to `--primary` and its paper to `--background`, so it picks up my coral and black without extra work.

### UI rules I had to repeat
- Test animation smoothness on my connected phone, not a simulator, and on every place the animation shows up: popups, picture-in-picture, call views. "Nothing feels wrong" from a self-review doesn't count.
- Connect animation states. Morph from one state into the next instead of cutting or crossfading between clips. Scroll and drag motion needs follow-through and a settle when input stops, never a dead stop.
- Never show system internals to end users: API operation names, account IDs, raw JSON, OAuth scopes, tokens, URLs with tokens, git or repository terms. Write cards, errors and empty states for the person using the product.
- Give each feature one home. Before adding a page, tab or nav entry, check whether an existing one should absorb it. Never list the same item twice on one screen.
- Screenshot every breakpoint before reporting. Look for missing card padding, overlapping elements, and decorative layers (mascots, parallax art) covering text or buttons.
- When a shared visual changes (mascot, design system, component), ship it to every surface: web, iOS, Android, widgets, popups. If one is left out, tell me up front.
- A push notification is one short line; the detail lives in the app. Format chat messages for the app that shows them (WhatsApp or Telegram markdown, not web markdown).
- Switching chats and views is instant. Prefetch on hover or intent, cache visited conversations, never reload a chat I just left.
- Charts run edge to edge inside their card. No inner frame or inset box, no axes the card doesn't need.
- One floating add button, not an "Add" button in every section. Repeated per-section controls are wasted space.
- Every setup step and empty state gets a one-click action or suggestion. No config fields to fill before anything works.
- Marketing visuals are sharp on the first pass: vector or retina-resolution art, never an upscaled crop.
- For a new visual direction, always show me 2 or 3 variations before building one out. You can make them in t3code with it's visualization tool!
- Explain special items with a hover info icon, not visible copy.
- Never put a card inside a card. No bordered or filled box around controls or content that already sit in a card, bar, sheet or dialog: buttons in a bottom bar stand on the page (a fade behind them at most), rows in a card get dividers, not boxes of their own.

# Ports
- Before opening a port, make sure that there are no other ports opened for that project! 
- Most of the time you don't need to close and re-open a port to test changes!

# Our usual Stack!
- Database & Backend: Convex (Refer to the Convex Skill and prefer the Convex CLI)
- Authentication & Billing: Clerk (You have access to the Clerk CLI)
- Package Manager & JavaScript Runtime: Bun (ALWAYS USE BUN INSTEAD OF NPM OR OTHER PACKAGE MANAGER)
- Full-stack Framework (Frontend & API Routes): Tanstack
- Desktop Apps: Ask me whether to use GPUix or Rune before starting a desktop app, unless the project already uses one of them. DOM-based ShadCN, Tailwind, and Motion components do not carry over directly to either.
  - [GPUix](https://github.com/remorses/gpuix): React, TypeScript, and Bun. Refer to [GPUix docs](https://gpuix.dev/) and its source/examples before implementation. Use GPUix components and styling for desktop UI.
  - [Rune](https://github.com/anomalyco/rune): Rust and Cargo, with its own GPU renderer, for macOS, Windows, Linux and the web. It is pre-release, so pin a rev of the `dev` branch. Start from `examples/hello` and `crates/rune/README.md`, and check your work headlessly by rendering PNGs and inspecting the element tree.
- UI: ALWAYS use ShadCN Components and Tailwind and Motion for the Animation
- Agent Framework: PI Durable
- Openrouter: As a Inference Provider
# Computer Use
IMPORTANT: Always make sure to not use the whole browser but only the pages you need, so other agents can do the same and also I can continue working on my browser! For every browser use task, use the browse chrome extention,

# TASK REPORTS

## Telegram Notifications
- After completing a significant task, or when blocked and needing the user, follow the global `telegram-notify` skill at `~/.claude/skills/telegram-notify/SKILL.md` and notify the user with BuddyTG.
- Use rich HTML and identify the agent, completed work, project/repository, branch or PR when applicable, results, and next step.
- `buddytg` lives at `~/.local/bin/buddytg`; notify once per task, never spam, and never print credentials or tokens.
## Active Goals
- When a UI task is active, send a screenshot with every progress update and final response.
## Video Recording
- When a task is big enough, like an e2e test or UI/UX overall, record it and send it to my telegram!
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
