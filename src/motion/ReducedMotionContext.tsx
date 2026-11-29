import { createContext, useContext, useEffect, useMemo, useState, type ReactNode } from 'react'

interface ReducedMotionContextValue {
  userReducedMotion: boolean
  systemReducedMotion: boolean
  reducedMotion: boolean
  setUserReducedMotion: (value: boolean) => void
}

const STORAGE_KEY = 'fc-reduced-motion'
const ReducedMotionContext = createContext<ReducedMotionContextValue | null>(null)

export function ReducedMotionProvider({ children }: { children: ReactNode }) {
  const [userReducedMotion, setUserState] = useState<boolean>(() => {
    if (typeof window === 'undefined') return false
    return localStorage.getItem(STORAGE_KEY) === 'true'
  })

  const [systemReducedMotion, setSystemReducedMotion] = useState<boolean>(() => {
    if (typeof window === 'undefined' || !window.matchMedia) return false
    return window.matchMedia('(prefers-reduced-motion: reduce)').matches
  })

  useEffect(() => {
    if (typeof window === 'undefined' || !window.matchMedia) return
    const mq = window.matchMedia('(prefers-reduced-motion: reduce)')
    const onChange = (e: MediaQueryListEvent) => setSystemReducedMotion(e.matches)
    setSystemReducedMotion(mq.matches)
    mq.addEventListener('change', onChange)
    return () => mq.removeEventListener('change', onChange)
  }, [])

  const reducedMotion = userReducedMotion || systemReducedMotion

  useEffect(() => {
    document.documentElement.dataset.reducedMotion = reducedMotion ? 'true' : 'false'
  }, [reducedMotion])

  const setUserReducedMotion = (value: boolean) => {
    setUserState(value)
    localStorage.setItem(STORAGE_KEY, value ? 'true' : 'false')
  }

  const value = useMemo(
    () => ({
      userReducedMotion,
      systemReducedMotion,
      reducedMotion,
      setUserReducedMotion,
    }),
    [userReducedMotion, systemReducedMotion, reducedMotion],
  )

  return (
    <ReducedMotionContext.Provider value={value}>
      {children}
    </ReducedMotionContext.Provider>
  )
}

export function useReducedMotion() {
  const ctx = useContext(ReducedMotionContext)
  if (!ctx) {
    throw new Error('useReducedMotion must be used within ReducedMotionProvider')
  }
  return ctx
}
