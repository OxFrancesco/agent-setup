---
name: frontend-design
description: Create distinctive, production-grade frontend interfaces with high design quality. Use this skill when the user asks to build web components, pages, artifacts, posters, or applications (examples include websites, landing pages, dashboards, React components, HTML/CSS layouts, or when styling/beautifying any web UI). Generates creative, polished code and UI design that avoids generic AI aesthetics.
license: Complete terms in LICENSE.txt
---

This skill guides creation of distinctive, production-grade frontend interfaces that avoid generic "AI slop" aesthetics. Implement real working code with exceptional attention to aesthetic details and creative choices.

The user provides frontend requirements: a component, page, application, or interface to build. They may include context about the purpose, audience, or technical constraints.

## Design Thinking

Before coding, understand the context and commit to a BOLD aesthetic direction:
- **Purpose**: What problem does this interface solve? Who uses it?
- **Tone**: Pick an extreme: brutally minimal, maximalist chaos, retro-futuristic, organic/natural, luxury/refined, playful/toy-like, editorial/magazine, brutalist/raw, art deco/geometric, soft/pastel, industrial/utilitarian, etc. There are so many flavors to choose from. Use these for inspiration but design one that is true to the aesthetic direction.
- **Constraints**: Technical requirements (framework, performance, accessibility).
- **Differentiation**: What makes this UNFORGETTABLE? What's the one thing someone will remember?

**CRITICAL**: Choose a clear conceptual direction and execute it with precision. Bold maximalism and refined minimalism both work - the key is intentionality, not intensity.

Then implement working code (HTML/CSS/JS, React, Vue, etc.) that is:
- Production-grade and functional
- Visually striking and memorable
- Cohesive with a clear aesthetic point-of-view
- Meticulously refined in every detail

## Frontend Aesthetics Guidelines

Focus on:
- **Typography**: Choose fonts that are beautiful, unique, and interesting. Avoid generic fonts like Arial and Inter; opt instead for distinctive choices that elevate the frontend's aesthetics; unexpected, characterful font choices. Pair a distinctive display font with a refined body font.
- **Color & Theme**: Commit to a cohesive aesthetic. Use CSS variables for consistency. Dominant colors with sharp accents outperform timid, evenly-distributed palettes.
- **Motion**: Use animations for effects and micro-interactions. Prioritize CSS-only solutions for HTML. Use Motion library for React when available. Focus on high-impact moments: one well-orchestrated page load with staggered reveals (animation-delay) creates more delight than scattered micro-interactions. Use scroll-triggering and hover states that surprise.
- **Spatial Composition**: Unexpected layouts. Asymmetry. Overlap. Diagonal flow. Grid-breaking elements. Generous negative space OR controlled density.
- **Backgrounds & Visual Details**: Create atmosphere and depth rather than defaulting to solid colors. Add contextual effects and textures that match the overall aesthetic. Apply creative forms like gradient meshes, noise textures, geometric patterns, layered transparencies, dramatic shadows, decorative borders, custom cursors, and grain overlays.

NEVER use generic AI-generated aesthetics like overused font families (Inter, Roboto, Arial, system fonts), cliched color schemes (particularly purple gradients on white backgrounds), predictable layouts and component patterns, and cookie-cutter design that lacks context-specific character.

Interpret creatively and make unexpected choices that feel genuinely designed for the context. No design should be the same. Vary between light and dark themes, different fonts, different aesthetics. NEVER converge on common choices (Space Grotesk, for example) across generations.

**IMPORTANT**: Match implementation complexity to the aesthetic vision. Maximalist designs need elaborate code with extensive animations and effects. Minimalist or refined designs need restraint, precision, and careful attention to spacing, typography, and subtle details. Elegance comes from executing the vision well.

## Francesco's Once-And-For-All UI Rules

Distilled from 1736 Codex prompts + 300 PI sessions. These are recurring frustrations — apply by default, don't wait to be told.

0. **Eyebrows are banned. No exceptions.** Never put a small uppercase, letter-spaced or monospace label above a heading or title: no kickers, overlines, section labels, step labels like `01 · SOURCE`, or category tags over a title. This holds in pages, diagrams, cards, slides and videos, even when a design system ships an Eyebrow component and even when the label looks useful. Put the information in the heading itself, or drop it.
1. **No decorative slop.** Never add slogans, hero sections, pills, cards, pulsating dots, badges, logo suffixes, fake live indicators, tech banners unless explicitly requested.
2. **No redundant framing.** Never add duplicate headings/sections, vanity counts, ordering captions (`newest first`), explanatory footers, second filter rows. Don't show stats if empty or 0.
3. **Use design language by default.** Use `oddfrancesco.com/design` by default. Save brand to plugin so it persists — don't make user re-send URL. Confirm with `Did u save the design language to our plugin?` pattern: persist, then Build, Check Types, Push.
4. **Respect palette exactly.** Default to black-and-white / dark-mode black with white outline unless told otherwise. Never invent blue bg. Ensure contrasty, fully visible text.
5. **Spacing/alignment must stick.** Center buttons to layout, equal top/bottom padding, aligned heights, consistent left padding. Test before claiming done.
6. **Fully responsive, mobile-first.** Nothing overlaps, no overflow, fixed card structure. Sidebar collapsed = icon not logo. Text stays one line or shrinks on small phones.
7. **Icons must apply and stay consistent.** Custom icon must show both closed and running. Verify all apps applied.
8. **Video overlays: captions bottom, components top.** Subtitles/captions always bottom. Info cards on top of video, never covering face/content. Use official per-agent icons, mask bg transparent when behind person.
9. **Human-readable labels only.** Plain words, no leaked internals, no cryptic settings names, single status filter.
10. **Always send visual proof.** With every UI change: screenshot / recording. For device work: test on connected device, send recording to Telegram. Don't claim done without evidence.

Remember: Claude is capable of extraordinary creative work. Don't hold back, show what can truly be created when thinking outside the box and committing fully to a distinctive vision.
