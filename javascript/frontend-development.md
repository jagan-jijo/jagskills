---
name: frontend-development
description: "Master orchestrator skill for frontend development. Coordinates taste-skill, gsap skill, impeccable design principles, and secure coding patterns. Defines how frontend code should be written, organized, and maintained for production quality."
---
# Frontend Development — Master Orchestrator Skill

## Overview

This is the **master orchestrator skill** that defines how frontend code should be written, organized, and maintained. It coordinates and integrates the following specialized skills:

- **jagskill** — Project-level coding conventions and structural patterns
- **[impeccable](https://github.com/pbakaus/impeccable)** — Design-to-code translation with pixel-perfect fidelity
- **[taste-skill](https://github.com/Leonxlnx/taste-skill)** — Component quality and consistency patterns (integrated into orchestrator quality gates)
- **[gsap-skill](https://github.com/GreenSock/GSAP)** — Animation and interaction patterns via GSAP (GreenSock Animation Platform)

**This skill acts as the master coordinator**. Each sub-skill defines specific aspects of frontend development, and this orchestrator ensures they work together cohesively for production-quality, secure, maintainable code.

## Core Orchestrator Principles

### 1. Design-First with impeccable
- Wireframe and design approved **before** any code is written
- Use impeccable for: typography scale, color palette, spacing rhythm, grid system
- Design fidelity: match spec exactly — no interpretation
- All components must reflect the design at all breakpoints

### 2. Component Quality with taste-skill
- taste-skill defines component quality patterns, consistency checks, and anti-pattern detection
- Every component must pass taste-skill quality gates before merge
- No repeated code — taste-skill identifies duplicate logic/components
- Component composition: small focused components composed together

### 3. Animations & Interactions with gsap-skill
- GSAP (GreenSock Animation Platform) for all animations
- gsap-skill defines: when to use GSAP, how to structure animations, performance best practices
- Scroll-triggered animations, hover states, modal transitions, loaders
- GSAP must be bundled via build pipeline — never CDN-only in production without fallback

### 4. Secure, Maintainable Code with jagskill- check every time when there is a front end code change or plans to change.
- jagskill conventions: naming, imports, type hints, error handling
- No sloppy development — every file must have module-level docstring
- No duplicated code — extract shared logic into reusable utilities
- Proper organization: `components/`, `services/`, `api/`, `styles/`, `utils/`

## Code Organization Structure

```
frontend/
├── components/           # UI components (presentational + container)
│   ├── atoms/            # Basic elements (Button, Input, Label)
│   ├── molecules/        # Composed elements (SearchBar, FormField)
│   ├── organisms/        # Complete sections (Header, Footer, Card)
│   └── templates/        # Page-level layouts
├── services/             # API services and fetch functions
│   ├── api/              # fetch/axios wrappers with error boundaries
│   ├── auth/             # Auth token management, refresh logic
│   └── cache/            # React Query / SWR configuration
├── styles/               # Styles and theming
│   ├── base/             # Reset, typography, variables
│   ├── components/       # Component-specific styles
│   ├── utilities/        # Mixins, functions, helpers
│   └── themes/           # Light/dark themes, color palettes
├── api/                  # Auto-generated API types from OpenAPI specs
├── hooks/                # Custom React hooks (useFetch, useAuth, etc.)
├── utils/                # Pure utilities (formatDate, capitalize, etc.)
├── types/                # TypeScript types and interfaces
├── tests/                # Component tests, integration tests
│   ├── unit/
│   ├── integration/
│   └── e2e/
└── config/               # Feature flags, feature toggles, environment config
```

## How Code Should Be Written

### Component Files
```markdown
# File: components/atoms/Button.tsx
# Master pattern — follow exactly

import React from 'react'
import styled from 'styled-components'
import { ForwardRefComponent } from '../../types'

interface ButtonProps {
  children: React.ReactNode
  variant?: 'primary' | 'secondary' | 'ghost'
  size?: 'sm' | 'md' | 'lg'
  disabled?: boolean
  onClick?: () => void
  testId?: string
}

const Button = React.forwardRef<HTMLElement, ButtonProps>(({
  children,
  variant = 'primary',
  size = 'md',
  disabled,
  onClick,
  testId,
}, ref) => {
  // Component logic here
})

Button.displayName = 'Button'

export { Button }
export type { ButtonProps }
```

**Rules:**
- Every component file has a module-level docstring describing its purpose
- Props are typed using TypeScript interfaces
- `displayName` is set for debugging
- Export both component and type
- No `console.log` in production components

### API Service Files
```markdown
# File: services/api/dashboard.ts
# Secure fetch with error boundaries

import fetch from 'isomorphic-fetch'
import type { AxiosError } from 'axios'

const API_BASE = '/api'

export interface DashboardStats {
  totalIncidents: number
  activeIncidents: number
  resolvedIncidents: number
  pendingIncidents: number
}

export interface FetchError {
  message: string
  code?: string
  status?: number
}

export async function getDashboardStats(): Promise<{
  data: DashboardStats | null
  error: FetchError | null
}> {
  try {
    const response = await fetch(`${API_BASE}/dashboard/stats`, {
      credentials: 'include',
      headers: {
        'Content-Type': 'application/json',
      },
    })

    if (!response.ok) {
      const error: FetchError = {
        message: `API returned ${response.status}`,
        code: `HTTP_${response.status}`,
        status: response.status,
      }
      return { data: null, error }
    }

    const data: DashboardStats = await response.json()
    return { data, error: null }
  } catch (err) {
    const error: FetchError = {
      message: err instanceof Error ? err.message : 'Unknown fetch error',
      code: 'NETWORK_ERROR',
      status: 0,
    }
    return { data: null, error }
  }
}
```

**Rules:**
- All fetch functions return `{ data, error }` tuple pattern
- `credentials: 'include'` for auth cookies
- Error objects have consistent shape (`FetchError` interface)
- Never swallow errors — always return them in the result
- Types defined for request/response shapes

### GSAP Animation Files
```markdown
# File: hooks/useHover.ts
# GSAP hover skill integration

import { useRef } from 'react'
import { gsap } from 'gsap'

interface UseHoverOptions {
  scale?: number
  duration?: number
  enabled?: boolean
}

export function useHover({
  scale = 1.1,
  duration = 0.2,
  enabled = true,
}: UseHoverOptions) {
  const elementRef = useRef<HTMLElement>()

  if (!enabled) return { ref: elementRef }

  const handleMouseEnter = () => {
    gsap.to(elementRef.current!, {
      scale,
      duration,
      ease: 'power2.out',
    })
  }

  const handleMouseLeave = () => {
    gsap.to(elementRef.current!, {
      scale: 1,
      duration,
      ease: 'power2.out',
    })
  }

  return { ref: elementRef, onMouseEnter: handleMouseEnter, onMouseLeave: handleMouseLeave }
}
```

**GSAP Skill Rules:**
- All GSAP animations go through defined hooks or utility functions
- Never use `gsap.globalTimeline()` directly in components
- Scroll animations use `ScrollTrigger` (if GSAP ScrollTrigger plugin)
- Animations are reversed on unmount (`return () => gsap.killTweensOf(...)`)
- Performance: use `transform` and `opacity` animates only (avoid layout thrashing)
- Bundle GSAP with build — configure tree-shaking

### Hook Files
```markdown
# File: hooks/useFetch.ts
# Secure data fetching hook

import { useState, useEffect, useCallback } from 'react'
import type { FetchError } from '../services/api/types'

interface UseFetchOptions<T> {
  enabled?: boolean
  refreshInterval?: number
  reFetchOnWindowFocus?: boolean
}

export function useFetch<T>(
  url: string,
  options: UseFetchOptions<T> = {}
) {
  const [data, setData] = useState<T | null>(null)
  const [loading, setLoading] = useState(true)
  const [error, setError] = useState<FetchError | null>(null)
  const [refetch, setRefetch] = useState(() => () => {})

  const fetchData = useCallback(async () => {
    if (!options.enabled) return

    setLoading(true)
    setError(null)

    const { data, error } = await services.api.getData<T>(url)

    if (error) {
      setError(error)
      setLoading(false)
      return
    }

    setData(data)
    setLoading(false)
  }, [url, options.enabled])

  useEffect(() => {
    fetchData()
    return () => {
      // Cleanup
    }
  }, [fetchData])

  useEffect(() => {
    if (options.refreshInterval) {
      const interval = setInterval(fetchData, options.refreshInterval)
      return () => clearInterval(interval)
    }
  }, [fetchData, options.refreshInterval])

  useEffect(() => {
    if (options.reFetchOnWindowFocus) {
      const handleFocus = () => {
        setRefetch(prev => {
          const newRefetch = async () => {
            await fetchData()
          }
          return newRefetch
        })
        window.addEventListener('focus', handleFocus)
        return () => window.removeEventListener('focus', handleFocus)
      }
      handleFocus()
    }
  }, [fetchData, options.reFetchOnWindowFocus])

  return { data, loading, error, refetch }
}
```

**Hook Rules:**
- Always return `{ data, loading, error, refetch }` pattern
- Handle enabled/disabled state
- Cleanup effects on unmount
- Re-fetch on window focus if configured
- Types generic for reusability

## Secure Frontend Development Rules

### 1. No Sloppy Development
- **Every file** must have a module-level docstring
- **TypeScript** required for all new code (`.tsx` not `.jsx`)
- **No `any` types** — use specific types or `<T>` generics
- **No inline styles** — use CSS modules, styled-components, or Tailwind
- **No `console.log`** in production — use proper logging
- **All imports** grouped: stdlib → third-party → local (alphabetical within groups)
- **Blank line** between import groups

### 2. No Repeated Code
- **Shared logic** goes into `utils/` or `hooks/`
- **Component composition** over inheritance — atoms → molecules → organisms
- **API services** in `services/api/` — never inline fetch in components
- **Styles** in `styles/` — never duplicate CSS across components
- ** taste-skill quality gates** run on every PR — catches duplicates

### 3. Proper Organization
- Feature-based directory structure (not directory-by-type for large projects)
- `components/` organized by atom/molecule/organism/template
- `services/` organized by feature domain (auth, dashboard, settings, etc.)
- `styles/` organized by base → components → utilities → themes
- `tests/` mirroring the source structure
- `config/` for feature flags and environment-specific settings

### 4. Animation Standards (gsap-skill)
- Use GSAP for all animations — no CSS-only transitions for complex animations
- Timing: `power1.inOut`, `power2.inOut`, `power3.inOut` for most cases
- Easing: never `linear` unless specifically intended
- Duration: 0.2s for micro-interactions, 0.5s-0.8s for page transitions
- On mount animations: use `useTimeline` or `useEffect` with GSAP
- On hover: use dedicated hooks (`useHover`, `useTap`, etc.)
- Scroll animations: `ScrollTrigger` with scrub and markers disabled in prod
- Exit animations: reverse on unmount, kill tweens

### 5. API Integration Standards
- All API calls go through `services/api/` module
- Use `credentials: 'include'` for session cookies
- Error boundaries at every data-fetch point
- Loading, empty, error, and success states on every page
- Refetch on window focus, interval, or manual trigger
- API responses typed with TypeScript interfaces

## Taste-Skill Integration

taste-skill provides quality checks that this orchestrator enforces:

### Quality Gates (run on every PR):
- [ ] No components with > 200 lines (without sub-components)
- [ ] No duplicate API fetch patterns — all go through `services/api/`
- [ ] No inline styles — all styles in `styles/`
- [ ] All components have TypeScript interfaces for props
- [ ] All GSAP animations go through hooks or `useTimeline`
- [ ] Every page has: Loading → Empty → Error → Data → Refetch states
- [ ] Color contrast WCAG AA verified
- [ ] Keyboard navigable (taborder, focus management)
- [ ] Responsive at mobile, tablet, desktop breakpoints

### taste-skill Reports:
- Generates `taste-report.json` with:
  - Component complexity scores
  - Duplicate code detection
  - Accessibility violations
  - Performance bottlenecks
  - Type coverage gaps

## Impeccable Design Integration

This orchestrator ensures impeccable design principles are translated to code:

### Design-to-Code Checklist:
- [ ] Typography: font-family, font-size, font-line-height, font-weight all match spec
- [ ] Color: exact hex values from palette, proper contrast ratios
- [ ] Spacing: margin/padding values from spacing scale (4px, 8px, 12px, 16px, 24px, 32px)
- [ ] Grid: components aligned to grid system (12-column, 16-column, or custom)
- [ ] Border radius: consistent values from design system
- [ ] Shadow: consistent shadow values from design system
- [ ] Interaction states: hover, focus, active, visited all styled

## GSAP Skill Integration

### When to Use GSAP:
- Micro-interactions: button hovers, form field animations
- Page transitions: entering/leaving page animations
- Scroll-triggered animations: reveal-on-scroll, progress bars
- Complex sequences: animation chains, syncing multiple elements
- NOT for: simple CSS transitions (use `transition` property for 0.2s ease changes)

### GSAP Structure:
```typescript
// Anti-pattern (avoid):
gsap.to(element, { x: 100 })  // in component body

// Preferred pattern (use):
export function useSlideIn(direction = 'left', duration = 0.5) {
  const element = useRef()
  const timeline = useTimeline()

  useEffect(() => {
    timeline.to(element.current!, {
      x: direction === 'left' ? -100 : 100,
      opacity: 1,
      duration,
      ease: 'power2.out',
    })
  }, [direction, duration])

  return { ref: element, timeline }
}
```

### GSAP Performance Rules:
- Always animate `transform` and `opacity` properties
- Never animate `width`, `height`, `top`, `left`, `right`, `bottom`
- Use `will-change: transform, opacity` on animated elements
- Kill tweens on unmount: `return () => gsap.killTweensOf(element)`
- Use `gsap.context()` for component-scoped animations when possible

## Implementation Checklist (Master Verification)

Before merging any frontend PR, this orchestrator requires:

### Component Checklist:
- [ ] Design approved per impeccable principles
- [ ] Component in correct atom/molecule/organism level
- [ ] TypeScript interface for all props
- [ ] `displayName` set
- [ ] Exported component AND type
- [ ] No `console.log` statements
- [ ] Accessible (ARIA labels, keyboard focus, color contrast)
- [ ] Responsive at 320px, 768px, 1440px, 1920px
- [ ] No inline styles — all in `styles/components/`
- [ ] Taste-skill quality gate passed

### Page/Route Checklist:
- [ ] Loading state (skeleton or spinner) on mount
- [ ] Empty state when no data available
- [ ] Error state with clear message + retry button
- [ ] Data state with content
- [ ] Refetch/retry functionality
- [ ] API calls go through `services/api/` — not inline fetch
- [ ] `credentials: 'include'` where auth needed
- [ ] GSAP animations use defined hooks/patterns
- [ ] Responsive at all breakpoints

### Style Checklist:
- [ ] Color palette from design system (not hardcoded hex values)
- [ ] Spacing scale used (4px base, multiples only)
- [ ] Typography from design system (not arbitrary font sizes)
- [ ] CSS modules / styled-components / Tailwind configured
- [ ] No duplicated CSS across components
- [ ] Dark mode support if applicable

### Performance Checklist:
- [ ] Bundle size monitored (analyze after build)
- [ ] Images optimized (WebP/AVIF, responsive `srcset`)
- [ ] Code splitting for route-level chunks
- [ ] Lazy load non-critical components
- [ ] Lighthouse CI passing (Core Web Vitals)
- [ ] GSAP animations performant (only transform/opacity)

### Security Checklist:
- [ ] No sensitive data in client code
- [ ] CSP headers configured
- [ ] XSS vulnerabilities checked
- [ ] Authentication tokens handled securely (`httpOnly` cookies, `credentials: 'include'`)
- [ ] No `console.log` of user data or tokens

## Skill Dependency Map

```
frontend-development (this orchestrator)
├── impeccable (design fidelity)
├── taste-skill (quality gates, duplicate detection)
├── gsap-skill (animation patterns)
├── jagskill (coding conventions, naming, imports)
└── ui-ux-pro-max-skill (advanced UI/UX patterns, optional)
```

## Getting Started

1. **Clone this skill** into your project's `knowledbase/skills/`
2. **Update `.jagskill`** with your project's actual conventions
3. **Configure taste-skill** quality gates for your team
4. **Set up GSAP** in your build pipeline (webpack/vite config)
5. **Run `jagskill` checker**: `python -m skills verify frontend`
6. **Start development** following the organization patterns above

## Revision History

| Date | Change | Author |
|------|--------|--------|
| 2026-08-19 | Initial master orchestrator creation | AI Assistant |
| — | Add taste-skill integration | — |
| — | Add gsap-skill animation patterns | — |
| — | Update impeccable references | — |
| — | Update organization structure | — |