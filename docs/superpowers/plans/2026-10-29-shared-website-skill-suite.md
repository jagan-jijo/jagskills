# Shared Website Skill Suite Implementation Plan

> **For agentic workers:** Use the existing jagskills workflow and verify every
> documentation change before reporting it. Do not commit, push, deploy, or
> delete files.

**Goal:** Make `/Volumes/ssd_local/dev_env/jagskills` the shared source of truth
for premium interactive website design, development, content, SEO, security,
rebuild, and skill-discovery guidance used by multiple OpenCode instances.

**Architecture:** Add one composite website workflow skill and one external
source registry, then wire both into the existing index, orchestrator, frontend,
assistant-integration, and Git guidance. Keep upstream repositories referenced
by URL and local skill name rather than vendoring their full trees. Update the
existing Websites workspace only as a compatibility bridge to the shared repo.

**Tech Stack:** Markdown skill documents, YAML frontmatter, OpenCode/jagskills
routing, Lenis, GSAP, Impeccable, taste-skill, Scroll Craft, Humanizer,
SEO audit, Cloudflare security audit, Expo skill discovery, and replica skill.

---

### Task 1: Add the upstream website skill registry

**Files:**
- Create: `common/website-skill-sources.md`

- [x] Record all requested upstream URLs, local route names, installed-path or
  fallback behavior, and the use case for each source.
- [x] State that agents must read the installed skill first, use the upstream
  repository when local content is missing or stale, and never claim a missing
  skill was invoked.
- [x] Include Expo as the discovery fallback and replica as the required route
  for rebuild requests.

### Task 2: Add the canonical website-development skill

**Files:**
- Create: `common/website-development.md`

- [x] Define the persona: senior interactive website developer and senior
  content writer who reads the target project and website folders before asking.
- [x] Require the design stack for website work: `impeccable`,
  `design-taste-frontend`, `scroll-craft`, and `ui-ux-pro-max`.
- [x] Require Lenis for smooth-scroll work and GSAP leaf skills for animation,
  with loading, reduced-motion, keyboard, anchor, cleanup, and performance gates.
- [x] Require Humanizer plus `common/humanise.md` for customer-facing copy and
  prohibit invented facts, claims, testimonials, or filler copy.
- [x] Require post-development SEO review and SEOmator audit, followed by the
  Cloudflare security-audit workflow with findings reported to the developer.
- [x] Route rebuild/replica work through `replica`/`replica-recon` before coding.
- [x] Require project lint, typecheck, build, tests, browser/visual checks, SEO,
  and security evidence before a completion claim.
- [x] Prohibit agent commits, pushes, deploys, destructive commands, and silent
  fixes outside scope; report changes for developer review.

### Task 3: Wire discovery and routing through jagskills

**Files:**
- Modify: `INDEX.md`
- Modify: `README.md`
- Modify: `common/master-orchestrator.md`
- Modify: `common/ai-assistant-integration.md`
- Modify: `javascript/frontend-development.md`
- Modify: `javascript/gsap-skill.md`

- [x] Add the composite skill and source registry to the catalog and workflow
  templates.
- [x] Route website, marketing, portfolio, redesign, scroll, copy, rebuild,
  SEO, and security work to the composite skill before narrower specialists.
- [x] Keep existing frontend and GSAP guidance intact while adding cross-links.
- [x] Make the shared `/Volumes/ssd_local/Websites` root an inspected input when
  available, with the current project directory as the fallback.

### Task 4: Enforce the no-agent-commit policy

**Files:**
- Modify: `common/git-hygiene.md`
- Modify: `common/master-orchestrator.md`
- Modify: `common/ai-assistant-integration.md`

- [x] State that agents never run `git commit`, `git push`, deploy, force-push,
  reset, checkout-overwrite, or destructive cleanup; the developer reviews and
  performs commits separately.
- [x] Require `git status`, `git diff`, verification evidence, and a concise
  handoff instead of a commit.
- [x] Preserve existing secret and artifact hygiene guidance.

### Task 5: Keep the Websites workspace in sync with the shared source

**Files:**
- Modify: `/Volumes/ssd_local/Websites/AGENTS.md`
- Modify: `/Volumes/ssd_local/Websites/persona/README.md`
- Modify: `/Volumes/ssd_local/Websites/persona/IDENTITY.md`
- Modify: `/Volumes/ssd_local/Websites/persona/SKILLS.md`
- Modify: `/Volumes/ssd_local/Websites/persona/SOURCES.md`
- Modify: `/Volumes/ssd_local/Websites/persona/WORKFLOW.md`

- [x] Point the workspace instructions at the new jagskills composite skill and
  source registry.
- [x] Add the requested SEO, Cloudflare security, Expo, and replica references
  without duplicating the complete upstream skill trees.
- [x] Preserve the existing website persona and project-specific instructions.

### Task 6: Verify the shared skill suite

**Files:**
- Inspect all changed Markdown files and the final Git diff.

- [x] Check frontmatter, fenced blocks, internal paths, upstream URLs, and the
  absence of current-project identifiers or secrets.
- [x] Run Markdown/YAML/Python-block checks available in the repository.
- [x] Confirm `git status` and `git diff` show only intended changes.
- [x] Record unavailable external tools or audits; do not claim them as run.
- [x] Do not commit or push.
