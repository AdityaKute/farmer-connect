import type { LoginResult } from '../types/auth'
import { mapApiErrorMessage, type SharedApiErrorPayload } from './errorMessages'

const API_URL = import.meta.env.VITE_API_URL || ''

let memoryAccessToken: string | null = null
let sessionExpiredHandler: (() => void) | null = null
let inFlightRefresh: Promise<string | null> | null = null

export function setAccessToken(token: string | null) {
  memoryAccessToken = token
}

export function getAccessToken(): string | null {
  return memoryAccessToken
}

export function onApiSessionExpired(cb: (() => void) | null) {
  sessionExpiredHandler = cb
}

export interface PaginatedResult<T> {
  items: T[]
  page: number
  page_size: number
  total: number
}

export class ApiError extends Error {
  status: number
  code: string
  fieldErrors: Record<string, string>
  isOffline: boolean

  constructor(
    message: string,
    status: number,
    code = `HTTP_${status}`,
    fieldErrors: Record<string, string> = {},
    isOffline = false,
  ) {
    super(message)
    this.name = 'ApiError'
    this.status = status
    this.code = code
    this.fieldErrors = fieldErrors
    this.isOffline = isOffline
  }

  localized(locale: 'mr' | 'en'): string {
    return mapApiErrorMessage(this.code, this.message, locale, this.isOffline)
  }
}

function buildUrl(path: string): string {
  if (!API_URL) return path
  return `${API_URL.replace(/\/$/, '')}${path}`
}

function usesSameOriginOrCredentials(): RequestCredentials | undefined {
  if (!API_URL) return 'include'
  try {
    if (typeof window !== 'undefined') {
      const target = new URL(API_URL, window.location.origin)
      if (target.origin === window.location.origin) return 'include'
    }
  } catch {
    // ignore malformed URL
  }
  return undefined
}

export async function refreshSessionToken(): Promise<string | null> {
  if (inFlightRefresh) return inFlightRefresh
  inFlightRefresh = (async () => {
    try {
      const storedRefresh =
        typeof sessionStorage !== 'undefined'
          ? sessionStorage.getItem('fc-refresh-token')
          : null
      const res = await fetch(buildUrl('/api/auth/refresh'), {
        method: 'POST',
        credentials: usesSameOriginOrCredentials(),
        headers: { 'Content-Type': 'application/json' },
        body: storedRefresh
          ? JSON.stringify({ refreshToken: storedRefresh })
          : undefined,
      })
      if (!res.ok) return null
      const data = (await res.json()) as { token?: string }
      if (data.token) {
        memoryAccessToken = data.token
        return data.token
      }
      return null
    } catch {
      return null
    } finally {
      inFlightRefresh = null
    }
  })()
  return inFlightRefresh
}

export async function apiRequest<T = unknown>(
  path: string,
  options: RequestInit = {},
  _retried = false,
): Promise<T> {
  const headers = new Headers(options.headers)
  if (options.body && !headers.has('Content-Type')) {
    headers.set('Content-Type', 'application/json')
  }
  if (memoryAccessToken) {
    headers.set('Authorization', `Bearer ${memoryAccessToken}`)
  }

  let response: Response
  try {
    response = await fetch(buildUrl(path), {
      ...options,
      headers,
      credentials: options.credentials ?? usesSameOriginOrCredentials(),
    })
  } catch {
    throw new ApiError('Network unreachable', 0, 'OFFLINE', {}, true)
  }

  if (
    response.status === 401 &&
    !_retried &&
    !path.includes('/api/auth/refresh') &&
    !path.includes('/api/auth/otp/')
  ) {
    const refreshed = await refreshSessionToken()
    if (refreshed) {
      return apiRequest<T>(path, options, true)
    }
    memoryAccessToken = null
    if (typeof sessionStorage !== 'undefined') {
      sessionStorage.removeItem('fc-refresh-token')
    }
    sessionExpiredHandler?.()
  }

  if (!response.ok) {
    let parsed: SharedApiErrorPayload = {}
    let raw = ''
    try {
      raw = await response.text()
      parsed = JSON.parse(raw) as SharedApiErrorPayload
    } catch {
      // plain text body
    }
    const msg = parsed.message || parsed.error || raw || `Request failed (${response.status})`
    const code = parsed.code || `HTTP_${response.status}`
    throw new ApiError(msg, response.status, code, parsed.fieldErrors || {})
  }

  if (response.status === 204) return undefined as T
  return response.json() as Promise<T>
}

export async function requestOtp(mobile: string) {
  return apiRequest<{ message: string; developmentOtp?: string }>('/api/auth/otp/request', {
    method: 'POST',
    body: JSON.stringify({ mobile }),
  })
}

export async function verifyOtp(mobile: string, otp: string) {
  return apiRequest<LoginResult>('/api/auth/otp/verify', {
    method: 'POST',
    body: JSON.stringify({ mobile, otp }),
  })
}
