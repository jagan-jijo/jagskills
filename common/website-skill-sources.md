---
name: website-skill-sources
description: "Use when choosing, locating, installing, or checking an external skill or library for website design, motion, content, SEO, security, Expo, or rebuild work."
---

# Website Skill Sources

This registry is the shared map for website-focused agents. Read the local skill
first when it exists. If it is missing or stale, read the upstream repository at
the URL below and say which source was used. Never claim an unavailable skill was
loaded.

Checked: 2026-10-29. Upstream repositories remain the source for their own changing
instructions. Read an installed local skill first; when it is missing or stale,
inspect the upstream entry point and use the approved repository or skill
installation path. Runtime libraries remain project dependencies.

## Source registry

| Route | Upstream source | Local source or fallback | Availability / status | Use when |
|---|---|---|---|---|
| `impeccable` | <https://github.com/pbakaus/impeccable> | `/Users/jagan/.opencode/skills/impeccable` | Local skill when installed; otherwise upstream | Design direction, interface audits, hierarchy, accessibility, polish |
| `design-taste-frontend` | <https://github.com/Leonxlnx/taste-skill> | `/Users/jagan/.opencode/skills/taste-skill/skills/taste-skill` | Local skill when installed; otherwise upstream | Custom landing pages, portfolios, redesigns, anti-template work |
| `scroll-craft` | <https://github.com/nateherkai/scroll-craft> | `plugins/nateherk-design/skills/scroll-craft/SKILL.md` in an approved clone | Load from an approved clone or upstream source | All website design work with scroll, layered composition, or cinematic motion |
| `lottiefiles-motion-design` | <https://github.com/LottieFiles/motion-design-skill> | `skills/motion-design/SKILL.md` from the upstream skill source | External skill; keep supporting references together | Base motion principles, timing, easing, state feedback, and universal UI motion |
| `genjutsu` | <https://github.com/AThevon/genjutsu> | `skills/*/SKILL.md` from the upstream skill source | External skill; load only the approved leaf | Interaction thesis, interaction quality, and 3D/R3F skill selection |
| `emil` | <https://github.com/emilkowalski/skills> | `skills/*/SKILL.md` from the upstream skill source | External skill; keep supporting recipe files together | Animation opportunities, micro-interactions, review, and performance |
| `lenis` | <https://github.com/darkroomengineering/lenis> | Project dependency and upstream docs | Runtime only; do not copy the library into this directory | Smooth scrolling that keeps native anchors, focus, sticky elements, and browser behavior intact |
| `gsap` | <https://github.com/greensock/gsap-skills> | `/Users/jagan/.opencode/skills/gsap-*` | Local skills when installed; runtime remains a project dependency | Timeline, ScrollTrigger, plugin, framework, performance, and utility work |
| `three.js` | <https://github.com/mrdoob/three.js> | Project dependency and official docs | Runtime only; use for approved 3D/WebGL work | 3D scenes, WebGL, and interactive spatial elements |
| `humanizer` | <https://github.com/blader/humanizer> | `/Users/jagan/.opencode/skills/humanize-writing` plus `common/humanise.md` | Local skill when installed; otherwise upstream | Customer-facing copy, rewrites, metadata, alt text, and structured descriptions |
| `seo-audit` | <https://github.com/seo-skills/seo-audit-skill> | `/Users/jagan/.agents/skills/everything-claude-code/seo` plus `npx @seomator/seo-audit` | Local skill or approved command | Post-build crawl, indexability, metadata, structured data, and Core Web Vitals review |
| `security-audit` | <https://github.com/cloudflare/security-audit-skill> | `common/security-audit.md` plus upstream skill when available | Local workflow plus approved upstream skill | Full post-development defensive audit and evidence-backed findings |
| `expo-overview` | <https://github.com/expo/skills> | Expo plugin or approved `skills` install | Discovery fallback; ask before global installation | Finding an Expo or React Native skill when the local registry has no match |
| `replica` | <https://github.com/Jakeschincariol/replica-skill> | `replica` / `replica-recon` plugin or approved local skill | External skill; use a clean-room workflow | Rebuild, replica, reverse-engineering, or screenshot-to-code requests |
| `ui-ux-pro-max` | Local UI UX Pro Max suite | `/Users/jagan/.agents/skills/ui-ux-pro-max-suite/ui-ux-pro-max` | Use the local suite when installed | Product UI, component states, charts, responsive behavior, and accessibility patterns |

## Upstream entry points

Use these files when the local route is missing or its version is unclear:

| Source | Upstream entry point or install note |
|---|---|
| Impeccable | `skill/SKILL.src.md`; `npx impeccable install`, then `/impeccable init` |
| Taste | `skills/taste-skill/SKILL.md`; `npx skills add https://github.com/Leonxlnx/taste-skill --skill design-taste-frontend` |
| Scroll Craft | `plugins/nateherk-design/skills/scroll-craft/SKILL.md`; keep its references, scripts, and templates with an approved clone |
| LottieFiles | `skills/motion-design/SKILL.md`; load its `director`, `patterns`, and `reference` files with the skill |
| Genjutsu | `skills/*/SKILL.md`; load the needed `_jutsu` references with the approved leaf skill |
| Emil | `skills/*/SKILL.md`; load each skill's supporting recipe, audit, catalog, or standards file |
| Lenis | `package.json` and upstream docs; install the runtime per project with `npm install lenis` |
| GSAP | `skills/llms.txt`; install the skills with `npx skills add https://github.com/greensock/gsap-skills` and the runtime with `npm install gsap` |
| Three.js | Official package and docs; install the runtime per project with `npm install three` and add `@types/three` when TypeScript needs it |
| Humanizer | `SKILL.md`; `npx skills add blader/humanizer --global --agent '*'` only with approval |
| SEO audit | `SKILL.md`; `npm install -g @seomator/seo-audit` or use `npx @seomator/seo-audit` |
| Security audit | `skills/security-audit/SKILL.md`; `npx skills add https://github.com/cloudflare/security-audit-skill --skill security-audit` |
| Expo | `plugins/expo/skills/expo-overview/SKILL.md`; load `expo-overview` before a leaf skill |
| Replica | `README.md` and the `replica-*` skills; use the upstream plugin or an approved local copy |

## Minimum source-specific gates

- **Impeccable:** run its context setup once per session and read the project or
  brand reference before proposing visual changes. If context setup reports a
  missing product reference, follow the upstream initialization instructions.
- **Taste:** use its anti-slop pre-flight and browser/screenshot checks. Its
  current upstream workflow expects Node 22+ and Chromium.
- **Scroll Craft:** produce `BRIEF.md`, page grammar, a feeling curve with one
  peak, and one signature move. Check desktop, mobile, and reduced motion.
- **LottieFiles:** define motion intent, timing, easing, and reduced-motion behavior
  before choosing a runtime. Keep motion useful when animation is disabled.
- **Genjutsu:** write and approve one interaction thesis before implementing the
  interaction. Load only the platform skill needed by the approved thesis.
- **Emil:** use the relevant animation, review, opportunity, and performance skill;
  avoid adding motion where the review says the page is already clear.
- **Lenis:** treat it as a runtime dependency. Preserve native scrolling behavior
  instead of wrapping the page in an inaccessible fake scroller.
- **GSAP:** use leaf guidance for the chosen integration. Scope contexts, clean
  up on unmount, and keep motion measurable.
- **Humanizer:** preserve facts and remove AI-writing patterns. Missing facts are
  questions, not invitations to invent copy.
- **SEO audit:** use the crawl/report/diff workflow and record the URL, flags,
  findings, and rerun status. The upstream skill advertises 373 checks; verify
  the installed version because repository metadata may lag that count.
- **Security audit:** follow its reconnaissance, attack mapping, source audit,
  validation, and report/remediation phases. Keep `confirmed`,
  `needs_validation`, and `rejected` verdicts separate.
- **Replica:** use clean-room reconnaissance, architecture notes, testing, and
  deployment safeguards. Do not copy private source, credentials, or protected
  assets without permission.
- **Three.js:** use only for an approved 3D/WebGL requirement. Measure bundle,
  loading, GPU, touch, keyboard, and reduced-motion costs before shipping.

## Routing rules

### Every website design

Load all four design authorities for a website design:

1. `impeccable` for the design audit and interaction quality.
2. `design-taste-frontend` for the visual direction and anti-template check.
3. `scroll-craft` for page grammar, scroll composition, and the signature move.
4. `ui-ux-pro-max` for component, responsive, and product-surface patterns.

Use the exact installed skill name where available. If `scroll-craft` is not
installed, stop before implementation and either read its upstream skill from an
approved clone or ask the developer to make it available. Do not replace it with
a guessed workflow.

### Motion and scrolling

Use the sources in this order:

1. LottieFiles for the motion language and quality bar.
2. Genjutsu for the approved interaction thesis.
3. Emil for animation opportunities, implementation, review, and performance.
4. GSAP, Lenis, and Three.js for the runtime behavior that the thesis needs.

Use `lenis` as the default smooth-scroll runtime only when the project needs
smooth scrolling. Load the relevant GSAP leaf skill rather than the whole GSAP
set: `gsap-core`, `gsap-scrolltrigger`, `gsap-timeline`, `gsap-plugins`,
`gsap-performance`, `gsap-react`, `gsap-frameworks`, or `gsap-utils`. Keep native
scroll, anchor links, keyboard focus, browser history, and reduced motion working.
Clean up every animation context on unmount.

### Copy, SEO, and security

- Load `humanizer` and `common/humanise.md` before writing visible or hidden copy.
- Run the local SEO skill and the SEO audit command after website development.
- Run the Cloudflare security-audit workflow after website development. Record
  confirmed, needs-validation, and rejected findings with file/line evidence.
- Fix findings that are in scope, then re-run the affected check. Return anything
  outside scope to the developer instead of hiding it.

### Missing-skill discovery

Use `expo/skills` as the discovery fallback when a requested website or Expo
skill is not present in this registry. Search first, inspect the source, and ask
before installing anything globally or changing a shared agent configuration.

### External skill refresh

The upstream repository and entry point are listed above. Read the local skill first,
then compare it with the upstream source when its version or behavior is unclear.
Install or refresh an external skill only with developer approval. Never copy a full
application tree or runtime library into this skills directory.

## Source and version discipline

- Prefer official repository files, release notes, and package documentation.
- Record the source URL and the observed version or commit when a workflow depends
  on a version-specific API.
- Treat local copies as potentially stale. Do not silently mix conflicting
  instructions from two versions.
- Do not silently change an installed external skill. Record the source and observed
  version when a workflow depends on version-specific behavior.
- Do not copy runtime libraries or upstream application repositories into this skills
  directory. Keep the registry and composite workflow small enough for every
  supported coding client to load.
