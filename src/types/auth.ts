export type BackendRole = 'FARMER' | 'ADMIN'
export type AppRole = 'farmer' | 'admin'

export interface AuthUser {
  id?: string
  name: string
  mobile: string
  role: BackendRole | string
  district?: string
  taluka?: string
  village?: string
  crops?: string
  landAcres?: number
  land_acres?: number
  irrigation?: string
}

export interface LoginResult extends AuthUser {
  token: string
  refreshToken?: string
  isNewUser?: boolean
}

export function normalizeRole(role: BackendRole | string): AppRole | null {
  const upper = String(role || '').toUpperCase()
  if (upper === 'FARMER') return 'farmer'
  if (upper === 'ADMIN') return 'admin'
  return null
}
