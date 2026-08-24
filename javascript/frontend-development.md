---
name: frontend-development
description: "Master orchestrator for frontend development: coordinates taste/ui-ux-pro-max/impeccable/gsap skills, defines project structure, component/API/hook patterns, and merge-gate checklists. Use for any UI architecture or review work."
---

# Frontend Development — Master Orchestrator

Coordinates specialized skills into one system:

| Concern | Source |
|---|---|
| Design direction + tokens | `taste` / `ui-ux-pro-max` / `impeccable` skills |
| Animation patterns | `gsap-skill` |
| Coding conventions | `.jagskill` / `jagskill` |

## Project Structure

```text
frontend/
├── components/
│   ├── atoms/            # Button, Input, Label
│   ├── molecules/        # SearchBar, FormField
│   ├── organisms/        # Header, Footer, Card
│   └── templates/        # Page-level layouts
├── services/
│   ├── api/              # fetch wrappers with error boundaries — ALL network calls live here
│   ├── auth/             # token management, refresh logic
│   └── cache/            # React Query / SWR config
├── styles/               # base/ components/ utilities/ themes/
├── api/                  # auto-generated types from OpenAPI specs
├── hooks/                # useFetch, useHover, ...
├── utils/                # pure functions
├── types/                # shared TS interfaces
├── tests/                # unit/ integration/ e2e/ (mirrors src)
└── config/               # feature flags, env config
```

For large apps prefer feature-based grouping of the same layers.

## Component Pattern

```typescript
// components/atoms/Button.tsx
import React from 'react'

export interface ButtonProps {
  children: React.ReactNode
  variant?: 'primary' | 'secondary' | 'ghost'
  size?: 'sm' | 'md' | 'lg'
  disabled?: boolean
  onClick?: () => void
  testId?: string
}

const Button = React.forwardRef<HTMLElement, ButtonProps>(
  ({ children, variant = 'primary', size = 'md', disabled, onClick, testId }, ref) => {
    // logic
  }
)
Button.displayName = 'Button'
export { Button }
```

Rules: TypeScript interfaces for all props · `displayName` set · export component AND type · no `console.log` in production · docstring/comment describing purpose.

## API Service Pattern

All fetches return `{ data, error }` — never throw past the boundary, never swallow:

```typescript
export async function getDashboardStats(): Promise<{ data: DashboardStats | null; error: FetchError | null }> {
  try {
    const response = await fetch(`${API_BASE}/dashboard/stats`, {
      credentials: 'include',
      headers: { 'Content-Type': 'application/json' },
    })
    if (!response.ok) {
      return { data: null, error: { message: `API returned ${response.status}`, code: `HTTP_${response.status}`, status: response.status } }
    }
    return { data: await response.json(), error: null }
  } catch (err) {
    return { data: null, error: { message: err instanceof Error ? err.message : 'Unknown fetch error', code: 'NETWORK_ERROR', status: 0 } }
  }
}
```

Rules: every call through `services/api/` (never inline fetch in components) · consistent `FetchError` shape · typed request/response.

## Hook Pattern

Data hooks return `{ data, loading, error, refetch }`; handle `enabled`; cleanup effects on unmount; optional `refreshInterval` + refetch-on-focus; generic over the data type. Animation hooks follow `gsap-skill`.

## Hard Rules

1. **No sloppy development**: TypeScript only (`.tsx`) · no `any` · no inline styles (CSS modules/styled-components/Tailwind) · imports grouped stdlib→third-party→local.
2. **No repeated code**: shared logic in `utils/` or `hooks/` · composition over inheritance · never duplicate CSS or fetch patterns — extend before creating.
3. **Animations** (see gsap-skill): hooks only, transform/opacity only, easing never `linear`, 0.2s micro / 0.5–0.8s transitions, kill tweens on unmount, CSS `transition` for trivial changes.
4. **Pages must implement all states**: Loading → Empty → Error (+retry) → Data.
5. **Security**: no secrets/tokens in client code · `credentials: 'include'` for auth cookies · CSP configured · XSS-checked rendering (escape or sanitize — see `rendering-untrusted-content.md`).

## Merge Gates

```text
Components:
- [ ] Correct atom/molecule/organism level; TS props interface; displayName
- [ ] No console.log; accessible (ARIA, keyboard, WCAG AA contrast)
- [ ] Responsive at 320 / 768 / 1440 / 1920px
- [ ] < 200 lines without sub-components

Pages:
- [ ] All four states implemented; API via services/api/; retry works
- [ ] Animations via hooks; reduced-motion honored

Styles:
- [ ] Colors/spacing/typography from design system tokens only — zero hardcoded hex/sizes
- [ ] Dark mode if applicable; no duplicated CSS

Performance:
- [ ] Bundle analyzed; route-level code splitting; lazy non-critical components
- [ ] Images optimized (WebP/AVIF, srcset); Core Web Vitals passing
```

## Skill Dependency Map

```text
frontend-development (orchestrator)
├── taste / ui-ux-pro-max   → design direction, implementation specs
├── impeccable              → polish/a11y audit
├── gsap-skill              → animation patterns
└── jagskill                → coding conventions
```
