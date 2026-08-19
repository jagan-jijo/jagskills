---
name: gsap-skill
description: "Use this skill to implement GSAP (GreenSock Animation Platform) animations and interactions following the gsap-skills framework and obsidian-memory-for-ai patterns. Integrates with program's memory vault for animated incident visualizations."
---
# GSAP Skill — Animation & Interaction Patterns

Use this skill to implement GSAP (GreenSock Animation Platform) animations and interactions for frontend development within the program project. This skill references the [gsap-skills](https://github.com/greensock/gsap-skills) framework and integrates with the [obsidian-memory-for-ai](https://github.com/jrcruciani/obsidian-memory-for-ai) specification via program's memory vault.

## When to Use

- Creating animations for incident visualizations in program dashboards
- Building interactive SIEM data charts and graphs
- Implementing hover states, modal transitions, and loaders
- Scroll-triggered animations for incident timelines
- Any frontend animation requiring professional-grade performance

**Note:** This skill is optimized for program's frontend development workflow (see `frontend-development.md` master orchestrator). It coordinates with `taste-skill` quality gates and `impeccable` design principles.

## Core Concepts

GSAP is the industry-standard animation library for JavaScript. This skill defines how to use it within the program project context, ensuring:
- **Performance**: Only animate `transform` and `opacity` properties
- **Organization**: All animations go through defined hooks/utilities
- **Consistency**: Follow program's animation timing/easing standards
- **Integration**: Work with memory vault for animated incident data
- **Accessibility**: Respect `prefers-reduced-motion` media query

## GSAP Integration with program Memory Vault

GSAP animations can visualizes data from program's memory vault. The obsidian-memory-for-ai spec stores facts/events that can be animated:

### Animated Data Sources

| Data Type | Memory Path | Animation Use Case |
|-----------|-------------|-------------------|
| **Incident facts** | `memory/facts/` | Color-coded incident severity animations |
| **Event timeline** | `memory/events/YYYY-MM-DD/` | Time-series incident animations |
| **Decision patterns** | `memory/decisions/` | Workflow animation visualizations |
| **Entity relationships** | `memory/_views/by-entity/` | Graph-like incident connection animations |

### Example: Animated Incident Severity

```markdown
# Memory Fact: Incident Severity
# File: memory/facts/incident/severity.md

```yaml
entity: incident
predicate: severity
value: critical
timestamp: 2026-08-19T10:30:00Z
```

GSAP animation to visualize critical incidents:

```typescript
// useIncidentAnimation.ts
import { useEffect } from 'react'
import { gsap } from 'gsap'
import { useQuery } from './useMemoryQuery'

interface IncidentSeverityAnimations {
  pulse: () => void
  flash: () => void
}

export function useIncidentAnimation(custName: string) {
  const { data: incidents } = useQuery(`memory/facts/${custName}/incidents`, {
    entity: 'incident',
    severity: 'critical',
  })

  useEffect(() => {
    if (!incidents?.length) return

    // Pulse animation on critical incident count
    const countElement = document.querySelector('.incident-counter')
    if (countElement) {
      gsap.to(countElement, {
        duration: 1,
        repeat: -1,
        yoyo: true,
        opacity: [0.5, 1],
        onComplete: () => {
          // Respect prefers-reduced-motion
          if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
            gsap.killTweensOf(countElement)
          }
        },
      })
    }
  }, [incidents])
}
```

## GSAP Animation Patterns

### 1. Micro-interactions (button hovers, form states)

```typescript
import { useRef } from 'react'
import { gsap } from 'gsap'

export function useHoverScale({
  scale = 1.1,
  duration = 0.2,
}: { scale?: number; duration?: number } = {}) {
  const elementRef = useRef()

  const handleMouseEnter = () => {
    if (!elementRef.current) return
    // Respect reduced motion
    if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
      return
    }
    gsap.to(elementRef.current, {
      duration,
      scale,
      ease: 'power2.out',
    })
  }

  const handleMouseLeave = () => {
    if (!elementRef.current) return
    gsap.to(elementRef.current, {
      duration,
      scale: 1,
      ease: 'power2.out',
    })
  }

  return { ref: elementRef, onMouseEnter: handleMouseEnter, onMouseLeave: handleMouseLeave }
}
```

### 2. Page Transitions

```typescript
import { gsap } from 'gsap'
import { useLocation } from 'react-router-dom'

export function usePageTransition() {
  const location = useLocation()

  useEffect(() => {
    // Outgoing page animation
    const tl = gsap.timeline({ paused: true })

    tl.to('.page-container', {
      duration: 0.6,
      opacity: 0,
      scale: 0.98,
      ease: 'power2.in',
    })

    tl.to('.loader', {
      duration: 0.4,
      opacity: 1,
      ease: 'power2.out',
    }, '<')

    tl.play()

    return () => {
      // Kill timeline on unmount
      tl.kill()
    }
  }, [location.pathname])
}
```

### 3. Scroll-triggered Animations (with ScrollTrigger)

```typescript
import { useEffect } from 'react'
import { gsap } from 'gsap'
import ScrollTrigger from 'gsap/ScrollTrigger'

gsap.registerPlugin(ScrollTrigger)

export function useScrollReveal({
  distance = '20px',
  duration = 0.8,
  delay = 0,
}: { distance?: string; duration?: number; delay?: number } = {}) {
  useEffect(() => {
    const elements = document.querySelectorAll('.reveal')

    elements.forEach((element, index) => {
      gsap.from(element, {
        duration,
        delay: delay + index * 0.1,
        distance,
        opacity: 0,
        ease: 'power2.out',
        scrollTrigger: {
          trigger: element,
          start: 'top 85%',
          toggleActions: 'play reverse play reverse',
          // Respect reduced motion
          onToggle: (active) => {
            if (window.matchMedia('(prefers-reduced-motion: reduce)').matches) {
              active ? gsap.show(element) : gsap.hide(element)
            }
          },
        },
      })
    })
  }, [duration, delay])
}
```

### 4. GSAP With program Memory Data

```typescript
import { useEffect } from 'react'
import { gsap } from 'gsap'
import { useAISCOMemory } from './useAISCOMemory'

export function useAnimatedIncidentTimeline() {
  const { data: events, isLoading } = useAISCOMemory('memory/events', {
    year: new Date().getFullYear(),
  })

  useEffect(() => {
    if (isLoading) return

    // Create timeline from memory events
    const timeline = gsap.timeline({
      onComplete: () => {
        // Trigger re-query when new events added
        window.addEventListener('storage', handleStorageEvent)
      },
    })

    events?.forEach((event, index) => {
      timeline.to('.timeline-line', {
        duration: 0.5,
        width: '20px',
        opacity: 1,
        ease: 'power2.out',
        delay: index * 0.15,
      })

      timeline.to('.incident-dot', {
        duration: 0.5,
        x: (index - events.length / 2) * 50,
        opacity: 1,
        ease: 'power2.out',
      })
    })

    return () => {
      timeline.kill()
      window.removeEventListener('storage', handleStorageEvent)
    }
  }, [data, isLoading])
}
```

## Integration with program Frontend Stack

### Required Setup

1. **Register GSAP plugin** (if using ScrollTrigger):

```typescript
// gsap-setup.ts
import { gsap } from 'gsap'
import ScrollTrigger from 'gsap/ScrollTrigger'

gsap.registerPlugin(ScrollTrigger)
```

2. **Add to `.jagskill` / `jagskill`**:

```markdown
# GSAP Configuration
GSAP plugins: [ScrollTrigger, MotionText]
Default easing: power2.out
Default duration: 0.5s
Respect prefers-reduced-motion: true
```

3. **Include in build pipeline** (vite/webpack):

```javascript
// vite.config.js
import { gsap } from 'gsap'
import ScrollTrigger from 'gsap/ScrollTrigger'
gsap.registerPlugin(ScrollTrigger)
```

### taste-skill Quality Gates for GSAP

Running on every PR:

- [ ] No GSAP animation > 2s duration (without justification)
- [ ] All animations respect `prefers-reduced-motion`
- [ ] GSAP registered plugins are documented
- [ ] No `gsap.globalTimeline()` usage — use component-scoped timelines
- [ ] Animations go through defined hooks (`useHoverScale`, `useScrollReveal`, etc.)
- [ ] Timeline cleanup on unmount (`tl.kill()` or `gsap.killTweensOf()`)
- [ ] Performance: only `transform` + `opacity` animates (no layout properties)
- [ ] GSAP CDN fallback for offline support

## GSAP Skill & Obsidian Memory for AI

This skill bridges GSAP animations with the [obsidian-memory-for-ai](https://github.com/jrcruciani/obsidian-memory-for-ai) specification used by program's memory vault.

### Memory-Aware Animation Patterns

| Memory Type | GSAP Integration | Example |
|-------------|-----------------|---------|
| **Facts** (`memory/facts/`) | Animate when new facts added | Pulse new critical incident counter |
| **Events** (`memory/events/`) | Timeline animations on scroll | Reveal incidents chronologically |
| **Decisions** (`memory/decisions/`) | Highlight decision points | Flash when decision made |
| **Entity views** (`memory/_views/`) | Graph animations | Connect related incidents |

### Query + Animate Example

```typescript
// useMemoryAnimation.ts
import { useEffect } from 'react'
import { gsap } from 'gsap'
import { useMemoryQuery } from './useMemoryQuery'

function useAnimatedCriticalIncidents() {
  const { data: facts, isLoading } = useMemoryQuery({
    entity: 'incident',
    severity: 'critical',
    vaultPath: 'memory/facts',
  })

  useEffect(() => {
    if (isLoading || !facts?.length) return

    // Create counter animation from memory vault data
    gsap.from('.incident-counter', {
      duration: 1,
      opacity: 0,
      y: -20,
      stagger: {
        amount: facts.length * 0.1,
        from: 'center',
      },
      ease: 'power2.out',
    })

    // Respect reduced motion
    const mq = window.matchMedia('(prefers-reduced-motion: reduce)')
    if (mq.matches) {
      gsap.set('.incident-counter', { opacity: 1, y: 0 })
      mq.addEventListener('change', handleReducedMotionChange)
    }

    return () => {
      if (mq.matches) {
        mq.removeEventListener('change', handleReducedMotionChange)
      }
    }
  }, [facts, isLoading])
}
```

## Skill Dependencies

```
gsap-skill
├── frontend-development.md (master orchestrator)
├── taste-skill (quality gates, duplicate detection)
├── impeccable (design principles for animations)
└── jagskill (coding conventions, naming, imports)
```

## Getting Started

1. **Add gsap-skill to your knowledge base** — copy to `.skills`
2. **Register GSAP in your app setup** — `gsap-register.ts`
3. **Configure taste-skill quality gates** — add GSAP checks to your PR template
4. **Use defined hooks** — don't write raw GSAP in component bodies
5. **Respect reduced motion** — always check `prefers-reduced-motion`
6. **Clean up on unmount** — kill timelines, kill tweens

## References

- **gsap-skills framework**: https://github.com/greensock/gsap-skills — Original GSAP patterns and examples
- **obsidian-memory-for-ai**: https://github.com/jrcruciani/obsidian-memory-for-ai — program memory vault integration
- **opencode-mem**: Reference framework for code memory skills (https://github.com/tickernelz/opencode-mem)
- **program frontend-development.md**: Master orchestrator skill — `frontend-development.md`
- **taste-skill**: Quality gate framework — `taste-skill` (if integrated in project)
- **impeccable**: Design-to-code principles — `impeccable` (if integrated in project)

## Revision History

| Date | Change | Author |
|------|--------|--------|
| 2026-08-19 | Initial GSAP skill creation | AI Assistant |
| — | Add memory vault integration | — |
| — | Add taste-skill quality gates | — |
| — | Add reduced motion support | — |
| — | Update GSAP plugin registration | — |
| — | Update hook patterns | — |