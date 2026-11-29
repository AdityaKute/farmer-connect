import { type RefObject, useEffect, useState } from 'react'
import { useGSAP } from '@gsap/react'
import gsap from 'gsap'
import { MOTION_TOKENS } from './tokens'
import { useReducedMotion } from './ReducedMotionContext'

gsap.registerPlugin(useGSAP)

/**
 * Animates `[data-fc-enter]` elements inside [scopeRef] using shared motion
 * tokens (12px slide + 30ms stagger capped at 8 items, total <= 400ms).
 * Automatically falls back to <= 100ms fade with zero transforms under reduced motion.
 */
export function usePageEntrance(
  scopeRef: RefObject<HTMLElement | null>,
  deps: unknown[] = [],
) {
  const { reducedMotion } = useReducedMotion()

  useGSAP(
    () => {
      const root = scopeRef.current
      if (!root) return
      const targets = Array.from(root.querySelectorAll<HTMLElement>('[data-fc-enter]'))
      if (targets.length === 0) return

      const capped = targets.slice(0, MOTION_TOKENS.staggerMaxItems)
      const mm = gsap.matchMedia()

      mm.add('(prefers-reduced-motion: reduce)', () => {
        gsap.fromTo(
          targets,
          { autoAlpha: 0, y: 0 },
          { autoAlpha: 1, y: 0, duration: MOTION_TOKENS.reducedFadeSec, overwrite: 'auto' },
        )
      })

      mm.add('(prefers-reduced-motion: no-preference)', () => {
        if (reducedMotion) {
          gsap.fromTo(
            targets,
            { autoAlpha: 0, y: 0 },
            { autoAlpha: 1, y: 0, duration: MOTION_TOKENS.reducedFadeSec, overwrite: 'auto' },
          )
          return
        }
        gsap.fromTo(
          capped,
          { autoAlpha: 0, y: MOTION_TOKENS.pageSlidePx },
          {
            autoAlpha: 1,
            y: 0,
            duration: MOTION_TOKENS.standardSec,
            ease: MOTION_TOKENS.enterEase,
            stagger: MOTION_TOKENS.staggerSec,
            clearProps: 'transform,opacity,visibility',
          },
        )
      })

      return () => mm.revert()
    },
    { scope: scopeRef, dependencies: [reducedMotion, ...deps] },
  )
}

/**
 * Smooth numeric count-up backed by GSAP and [MOTION_TOKENS.emphasisSec].
 */
export function useCountUpValue(target: number) {
  const { reducedMotion } = useReducedMotion()
  const [display, setDisplay] = useState(target)

  useEffect(() => {
    if (reducedMotion) {
      setDisplay(target)
      return
    }
    const obj = { val: 0 }
    const tween = gsap.to(obj, {
      val: target,
      duration: MOTION_TOKENS.emphasisSec,
      ease: MOTION_TOKENS.enterEase,
      onUpdate: () => setDisplay(Math.round(obj.val)),
    })
    return () => {
      tween.kill()
    }
  }, [target, reducedMotion])

  return display
}
