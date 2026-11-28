import type { ReactNode } from 'react'

export type IconName =
  | 'home' | 'market' | 'updates' | 'ai' | 'profile' | 'bell' | 'pin'
  | 'cloud' | 'arrow' | 'leaf' | 'alert' | 'seed' | 'scheme' | 'search'
  | 'tasks' | 'submit' | 'history' | 'users' | 'reports' | 'settings'
  | 'check' | 'clock' | 'camera' | 'menu' | 'close' | 'chevron'

export function Icon({ name, size = 20 }: { name: IconName; size?: number }) {
  const paths: Record<IconName, ReactNode> = {
    home: <><path d="m3 10 9-7 9 7"/><path d="M5 9v11h14V9M9 20v-7h6v7"/></>,
    market: <><path d="M4 9h16l-2-5H6L4 9Z"/><path d="M5 9v11h14V9M9 20v-6h6v6"/><path d="M4 9c0 2 3 2 4 0 1 2 3 2 4 0 1 2 3 2 4 0 1 2 4 2 4 0"/></>,
    updates: <><path d="M5 4h14v16H5z"/><path d="M8 8h8M8 12h8M8 16h5"/></>,
    ai: <><path d="M12 3a4 4 0 0 0-4 4v1a4 4 0 0 0-2 7.5V20l4-2h2a5 5 0 0 0 4-8V7a4 4 0 0 0-4-4Z"/><path d="M9 11h.01M13 11h.01M10 14h3"/></>,
    profile: <><circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/></>,
    bell: <><path d="M18 8a6 6 0 0 0-12 0c0 7-3 7-3 9h18c0-2-3-2-3-9M10 21h4"/></>,
    pin: <><path d="M20 10c0 5-8 11-8 11S4 15 4 10a8 8 0 1 1 16 0Z"/><circle cx="12" cy="10" r="2.5"/></>,
    cloud: <><path d="M6 18h11a4 4 0 0 0 .7-7.9A6 6 0 0 0 6.4 9 4.5 4.5 0 0 0 6 18Z"/><path d="m8 21 1-2M13 21l1-2"/></>,
    arrow: <><path d="M4 17 10 11l4 4 6-7"/><path d="M15 8h5v5"/></>,
    leaf: <><path d="M20 4C11 4 5 8 5 15c0 3 2 5 5 5 7 0 10-7 10-16Z"/><path d="M4 21c3-6 7-9 12-12"/></>,
    alert: <><path d="M12 3 2 21h20L12 3Z"/><path d="M12 9v5M12 18h.01"/></>,
    seed: <><path d="M12 21v-9"/><path d="M12 15C5 15 4 9 4 6c6 0 8 3 8 9Z"/><path d="M12 12c0-5 4-7 8-7 0 5-2 8-8 8Z"/></>,
    scheme: <><path d="M4 6h16v14H4zM8 3v6M16 3v6M4 10h16"/><path d="m8 15 2 2 5-5"/></>,
    search: <><circle cx="11" cy="11" r="7"/><path d="m20 20-4-4"/></>,
    tasks: <><path d="M9 5h11M9 12h11M9 19h11"/><path d="m3 5 1 1 2-2M3 12l1 1 2-2M3 19l1 1 2-2"/></>,
    submit: <><path d="M12 20V4M6 10l6-6 6 6"/><path d="M4 16v5h16v-5"/></>,
    history: <><path d="M3 12a9 9 0 1 0 3-6.7L3 8"/><path d="M3 3v5h5M12 7v6l4 2"/></>,
    users: <><circle cx="9" cy="8" r="4"/><path d="M2 21a7 7 0 0 1 14 0M16 4a4 4 0 0 1 0 8M17 15a6 6 0 0 1 5 6"/></>,
    reports: <><path d="M6 3h12v18H6zM9 8h6M9 12h6M9 16h4"/></>,
    settings: <><circle cx="12" cy="12" r="3"/><path d="M19.4 15a2 2 0 0 0 .4 2.2l.1.1-2.8 2.8-.1-.1a2 2 0 0 0-2.2-.4 2 2 0 0 0-1.2 1.8V22H9.6v-.6A2 2 0 0 0 8.4 19.6a2 2 0 0 0-2.2.4l-.1.1-2.8-2.8.1-.1A2 2 0 0 0 3.8 15 2 2 0 0 0 2 13.8V10h.6a2 2 0 0 0 1.2-1.8A2 2 0 0 0 3.4 6l-.1-.1 2.8-2.8.1.1a2 2 0 0 0 2.2.4A2 2 0 0 0 9.6 2H14v.6a2 2 0 0 0 1.2 1.2 2 2 0 0 0 2.2-.4l.1-.1 2.8 2.8-.1.1a2 2 0 0 0-.4 2.2A2 2 0 0 0 22 9.6V14h-.6a2 2 0 0 0-2 1Z"/></>,
    check: <path d="m4 12 5 5L20 6"/>,
    clock: <><circle cx="12" cy="12" r="9"/><path d="M12 7v6l4 2"/></>,
    camera: <><path d="M4 7h4l2-3h4l2 3h4v13H4z"/><circle cx="12" cy="13" r="4"/></>,
    menu: <path d="M4 6h16M4 12h16M4 18h16"/>,
    close: <path d="m5 5 14 14M19 5 5 19"/>,
    chevron: <path d="m9 18 6-6-6-6"/>,
  }
  return <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" aria-hidden>{paths[name]}</svg>
}
