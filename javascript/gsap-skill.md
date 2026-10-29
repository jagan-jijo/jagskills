---
name: gsap-skill
description: "Use when implementing GSAP animations or interactions: React hooks for hover/page-transition/scroll-reveal, ScrollTrigger registration, Lenis synchronization, performance rules, reduced-motion support, and timeline cleanup."
---

# GSAP Skill — Animation & Interaction Patterns

Industry-standard JS animation library. Rules that hold everywhere:

- **Performance**: only animate `transform` and `opacity` — never layout properties.
- **Accessibility**: every animation honors `prefers-reduced-motion`.
- **Organization**: animations go through defined hooks/utilities; no raw GSAP in component bodies.
- **Cleanup**: kill timelines/tweens on unmount (`tl.kill()` / `gsap.killTweensOf()`).
- No `gsap.globalTimeline()` usage — component-scoped timelines only.
- For website motion, follow the shared order: LottieFiles intent, approved
  Genjutsu interaction thesis, Emil animation guidance, then GSAP/Lenis/Three.js
  runtime implementation.
- For website work, load `common/website-development.md` and the matching GSAP
  leaf skill from `common/website-skill-sources.md` before writing motion code.

## Setup

```typescript
import { gsap } from 'gsap'
import ScrollTrigger from 'gsap/ScrollTrigger'

gsap.registerPlugin(ScrollTrigger)   // once, in app setup
```

Record conventions in `.jagskill`: plugins in use, default easing (`power2.out`), default duration (0.5s).

## Lenis synchronization

When a website uses Lenis, keep it as the scroll owner and connect GSAP's
ScrollTrigger through the supported update/sync path. Refresh triggers after
images, fonts, or route content change. Preserve native anchors, keyboard focus,
sticky elements, browser history, and reduced-motion behavior. Destroy both the
Lenis instance and the GSAP context on unmount.

## Hook Patterns

### Micro-interactions (hover states)

```typescript
export function useHoverScale({ scale = 1.1, duration = 0.2 } = {}) {
  const elementRef = useRef<HTMLElement>(null)
  const onMouseEnter = () => {
    if (!elementRef.current || window.matchMedia('(prefers-reduced-motion: reduce)').matches) return
    gsap.to(elementRef.current, { duration, scale, ease: 'power2.out' })
  }
  const onMouseLeave = () => {
    if (elementRef.current) gsap.to(elementRef.current, { duration, scale: 1, ease: 'power2.out' })
  }
  return { ref: elementRef, onMouseEnter, onMouseLeave }
}
```

### Page transitions

```typescript
export function usePageTransition(pathname: string) {
  useEffect(() => {
    const transitionTimeline = gsap.timeline({ paused: true })
    transitionTimeline.to('.page-container', { duration: 0.6, opacity: 0, scale: 0.98, ease: 'power2.in' })
      .to('.loader', { duration: 0.4, opacity: 1 }, '<')
    transitionTimeline.play()
    return () => transitionTimeline.kill()          // cleanup on unmount
  }, [pathname])
}
```

### Scroll-triggered reveal

```typescript
export function useScrollReveal(selector = '.reveal') {
  useEffect(() => {
    document.querySelectorAll(selector).forEach((element, index) => {
      gsap.from(element, {
        duration: 0.8,
        delay: index * 0.1,
        y: 20,
        opacity: 0,
        ease: 'power2.out',
        scrollTrigger: { trigger: element, start: 'top 85%', toggleActions: 'play reverse play reverse' },
      })
    })
  }, [selector])
}
```

### Reduced-motion guard (apply before animating)

```typescript
const prefersReducedMotion = () =>
  window.matchMedia('(prefers-reduced-motion: reduce)').matches

if (prefersReducedMotion()) {
  gsap.set(target, { opacity: 1, y: 0 })   // final state, no motion
  return
}
```

## Quality Gates (check on every PR)

- [ ] No animation > 2s duration without justification
- [ ] All animations respect `prefers-reduced-motion`
- [ ] Registered plugins documented in app setup
- [ ] Component-scoped timelines only; cleanup on unmount
- [ ] Animations go through hooks, not inline in component bodies
- [ ] Only `transform` + `opacity` animated

References: [GSAP docs](https://gsap.com/docs/) · [ScrollTrigger](https://gsap.com/docs/Plugins/ScrollTrigger/)
