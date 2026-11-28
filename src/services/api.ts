const API_URL = import.meta.env.VITE_API_URL || 'http://localhost:8080'

export class ApiError extends Error {
  status: number

  constructor(message: string, status: number) {
    super(message)
    this.name = 'ApiError'
    this.status = status
  }
}

export async function apiRequest<T = unknown>(
  path: string,
  options: RequestInit = {},
): Promise<T> {
  const token = localStorage.getItem('farmer-connect-token')
  const headers = new Headers(options.headers)
  if (options.body && !headers.has('Content-Type')) {
    headers.set('Content-Type', 'application/json')
  }
  if (token) headers.set('Authorization', `Bearer ${token}`)

  const response = await fetch(`${API_URL}${path}`, { ...options, headers })
  if (!response.ok) {
    if (response.status === 401) {
      localStorage.removeItem('farmer-connect-token')
    }
    let body = ''
    try {
      body = await response.text()
    } catch {
      body = ''
    }
    throw new ApiError(body || `Request failed (${response.status})`, response.status)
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
  return apiRequest<{
    token: string
    role: string
    name: string
    mobile: string
  }>('/api/auth/otp/verify', {
    method: 'POST',
    body: JSON.stringify({ mobile, otp }),
  })
}
