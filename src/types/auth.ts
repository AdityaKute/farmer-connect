export type BackendRole = 'FARMER' | 'SHETSAHAKARI' | 'ADMIN'
export type AppRole = 'farmer' | 'agent' | 'admin'

export interface AuthUser {
  name: string
  mobile: string
  role: BackendRole
}

export interface LoginResult extends AuthUser {
  token: string
}

export function normalizeRole(role: BackendRole | string): AppRole | null {
  if (role === 'FARMER') return 'farmer'
  if (role === 'SHETSAHAKARI' || role === 'AGENT') return 'agent'
  if (role === 'ADMIN') return 'admin'
  return null
}
