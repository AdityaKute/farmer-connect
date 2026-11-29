import { en } from './en'
import { mr } from './mr'
import { createContext, useContext, useEffect, useMemo, useState, type ReactNode } from 'react'

export type Locale = 'mr' | 'en'

export const i18n = { mr, en } as const

export function getLocale(): Locale {
  if (typeof window === 'undefined') return 'mr'
  const saved = localStorage.getItem('farmer-connect-locale')
  return saved === 'en' ? 'en' : 'mr'
}

export function setLocaleStorage(locale: Locale) {
  localStorage.setItem('farmer-connect-locale', locale)
  document.documentElement.lang = locale
}

export function formatDate(date: Date | string, locale: Locale, options?: Intl.DateTimeFormatOptions) {
  return new Intl.DateTimeFormat(locale === 'mr' ? 'mr-IN' : 'en-IN', options).format(
    typeof date === 'string' ? new Date(date) : date,
  )
}

export function formatNumber(value: number, locale: Locale, options?: Intl.NumberFormatOptions) {
  return new Intl.NumberFormat(locale === 'mr' ? 'mr-IN' : 'en-IN', options).format(value)
}

interface LocaleContextValue {
  locale: Locale
  setLocale: (locale: Locale) => void
  t: (marathi: string, english: string) => string
}

const LocaleContext = createContext<LocaleContextValue | null>(null)

export function LocaleProvider({ children }: { children: ReactNode }) {
  const [locale, updateLocale] = useState<Locale>(getLocale)

  const setLocale = (next: Locale) => {
    updateLocale(next)
    setLocaleStorage(next)
  }

  useEffect(() => {
    setLocaleStorage(locale)
    document.title = locale === 'mr' ? 'शेतकरी कनेक्ट' : 'Farmer Connect'
  }, [locale])

  const value = useMemo<LocaleContextValue>(
    () => ({
      locale,
      setLocale,
      t: (marathi, english) => (locale === 'mr' ? marathi : english),
    }),
    [locale],
  )

  return <LocaleContext.Provider value={value}>{children}</LocaleContext.Provider>
}

export function useLocale() {
  const context = useContext(LocaleContext)
  if (!context) throw new Error('useLocale must be used within LocaleProvider')
  return context
}
