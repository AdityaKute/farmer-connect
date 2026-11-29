import { useEffect, useRef, useState, type FormEvent } from 'react'
import { useAuth } from '../../../auth/AuthContext'
import { Icon } from '../../../components/AppIcons'
import { Badge, Card, SectionTitle } from '../../../components/ui'
import { useLocale } from '../../../i18n/index.tsx'
import { apiRequest, ApiError } from '../../../services/api'
import { useReducedMotion } from '../../../motion/ReducedMotionContext'
import { usePageEntrance } from '../../../motion/useGsap'

export function FarmerProfile() {
  const { user, logout } = useAuth()
  const { locale, setLocale, t } = useLocale()
  const { userReducedMotion, setUserReducedMotion } = useReducedMotion()
  const scopeRef = useRef<HTMLDivElement>(null)

  const [panel, setPanel] = useState<'edit' | 'notifications' | 'account' | null>(null)
  const [name, setName] = useState(user?.name || '')
  const [district, setDistrict] = useState(user?.district || 'Ahmednagar')
  const [taluka, setTaluka] = useState(user?.taluka || 'Rahuri')
  const [village, setVillage] = useState(user?.village || '')
  const [crops, setCrops] = useState(user?.crops || 'सोयाबीन, कांदा')
  const [landAcres, setLandAcres] = useState(String(user?.land_acres ?? user?.landAcres ?? '4.5'))
  const [irrigation, setIrrigation] = useState(user?.irrigation || 'विहीर, ठिबक')
  const [saving, setSaving] = useState(false)
  const [message, setMessage] = useState('')
  const [prefs, setPrefs] = useState({ weather: true, market: true, pest: true, sms: false })

  usePageEntrance(scopeRef, [])

  useEffect(() => {
    if (!panel) return
    const onKey = (e: KeyboardEvent) => {
      if (e.key === 'Escape') setPanel(null)
    }
    window.addEventListener('keydown', onKey)
    return () => window.removeEventListener('keydown', onKey)
  }, [panel])

  const initials = user?.name?.split(/\s+/).slice(0, 2).map(p => p[0]).join('').toUpperCase() || 'रा'

  const saveProfile = async (event: FormEvent) => {
    event.preventDefault()
    if (!name.trim()) return
    setSaving(true)
    setMessage('')
    try {
      await apiRequest('/api/farmer/profile', {
        method: 'PATCH',
        body: JSON.stringify({
          name: name.trim(),
          district: district.trim(),
          taluka: taluka.trim(),
          village: village.trim(),
          crops: crops.trim(),
          landAcres: Number(landAcres) || 2.0,
          irrigation: irrigation.trim(),
        }),
      })
      setMessage(t('प्रोफाइल माहिती जतन केली.', 'Profile saved successfully.'))
      setPanel(null)
    } catch (err) {
      setMessage(err instanceof ApiError ? err.localized(locale) : t('माहिती जतन करता आली नाही.', 'Save failed.'))
    } finally {
      setSaving(false)
    }
  }

  return (
    <div ref={scopeRef} className="content narrow-content">
      <div className="page-heading" data-fc-enter>
        <div>
          <p className="eyebrow">{t('खाते आणि प्राधान्ये', 'Account & Preferences')}</p>
          <h1>{t('माझे प्रोफाइल', 'My Profile')}</h1>
        </div>
        <button className="secondary-btn" type="button" onClick={() => setPanel('edit')}>
          {t('संपादित करा', 'Edit Profile')}
        </button>
      </div>

      <Card className="profile-card" data-fc-enter>
        <div className="avatar">{initials}</div>
        <div>
          <h2>{name || user?.name || t('शेतकरी', 'Farmer')}</h2>
          <p>+91 {user?.mobile || ''}</p>
          <Badge tone="green"><Icon name="check" size={13} /> {t('सत्यापित शेतकरी खाते', 'Verified Farmer')}</Badge>
        </div>
      </Card>

      <div className="profile-grid" data-fc-enter>
        <Card>
          <SectionTitle title={t('वैयक्तिक माहिती', 'Personal Info')} />
          <div className="info-row"><span>{t('गाव / तालुका / जिल्हा', 'Location')}</span><b>{[village, taluka, district].filter(Boolean).join(', ')}</b></div>
          <div className="info-row"><span>{t('भाषा', 'Language')}</span><b>{locale === 'mr' ? 'मराठी' : 'English'}</b></div>
        </Card>
        <Card>
          <SectionTitle title={t('शेती माहिती', 'Farm Info')} />
          <div className="info-row"><span>{t('पिके', 'Crops')}</span><b>{crops}</b></div>
          <div className="info-row"><span>{t('जमीन / सिंचन', 'Land / Irrigation')}</span><b>{landAcres} ac · {irrigation}</b></div>
        </Card>
      </div>

      <Card className="settings-list" data-fc-enter>
        <button type="button" onClick={() => setLocale(locale === 'mr' ? 'en' : 'mr')}>
          <span className="setting-icon"><Icon name="updates" /></span>
          <div><b>{t('भाषा बदला / Switch Language', 'Language / भाषा')}</b><small>{locale === 'mr' ? 'सध्या: मराठी (English साठी क्लिक करा)' : 'Current: English (Click for Marathi)'}</small></div>
          <Icon name="chevron" />
        </button>
        <button type="button" onClick={() => setUserReducedMotion(!userReducedMotion)} aria-pressed={userReducedMotion}>
          <span className="setting-icon"><Icon name="settings" /></span>
          <div><b>{t('कमी अ‍ॅनिमेशन (Reduced Motion)', 'Reduced Motion')}</b><small>{userReducedMotion ? t('चालू — साधे मोशन', 'Enabled — subtle fades only') : t('बंद — पूर्ण मोशन', 'Off — standard transitions')}</small></div>
          <Badge tone={userReducedMotion ? 'green' : 'gray'}>{userReducedMotion ? 'ON' : 'OFF'}</Badge>
        </button>
        <button type="button" onClick={() => setPanel('notifications')}>
          <span className="setting-icon"><Icon name="bell" /></span>
          <div><b>{t('सूचना सेटिंग्ज', 'Notification Settings')}</b><small>{t('हवामान, बाजार भाव आणि कीड सूचना', 'Weather, market and pest alerts')}</small></div>
          <Icon name="chevron" />
        </button>
        <button type="button" onClick={() => setPanel('account')}>
          <span className="setting-icon"><Icon name="profile" /></span>
          <div><b>{t('खाते व लॉगआउट', 'Account & Sign Out')}</b><small>{t('डेटा निर्यात आणि लॉगआउट', 'Export data or sign out')}</small></div>
          <Icon name="chevron" />
        </button>
      </Card>

      {message && <p className="profile-message" role="status">{message}</p>}

      {panel && (
        <div
          className="modal-backdrop"
          role="presentation"
          onMouseDown={e => {
            if (e.target === e.currentTarget) setPanel(null)
          }}
        >
          <section className="modal-card" role="dialog" aria-modal="true">
            <div className="modal-head">
              <h2>
                {panel === 'edit'
                  ? t('प्रोफाइल संपादित करा', 'Edit Profile')
                  : panel === 'notifications'
                    ? t('सूचना सेटिंग्ज', 'Notifications')
                    : t('खाते सेटिंग्ज', 'Account Settings')}
              </h2>
              <button type="button" onClick={() => setPanel(null)} aria-label={t('बंद करा', 'Close')}>
                <Icon name="close" />
              </button>
            </div>

            {panel === 'edit' && (
              <form className="modal-form" onSubmit={e => void saveProfile(e)}>
                <label><span>{t('पूर्ण नाव', 'Full Name')}</span><input value={name} onChange={e => setName(e.target.value)} required /></label>
                <label><span>{t('जिल्हा', 'District')}</span><input value={district} onChange={e => setDistrict(e.target.value)} /></label>
                <label><span>{t('तालुका', 'Taluka')}</span><input value={taluka} onChange={e => setTaluka(e.target.value)} /></label>
                <label><span>{t('गाव', 'Village')}</span><input value={village} onChange={e => setVillage(e.target.value)} /></label>
                <label><span>{t('पिके', 'Crops')}</span><input value={crops} onChange={e => setCrops(e.target.value)} /></label>
                <label><span>{t('जमीन (एकर)', 'Land (Acres)')}</span><input type="number" step="0.5" min="0" value={landAcres} onChange={e => setLandAcres(e.target.value)} /></label>
                <label><span>{t('सिंचन प्रकार', 'Irrigation')}</span><input value={irrigation} onChange={e => setIrrigation(e.target.value)} /></label>
                <div className="modal-actions">
                  <button type="button" className="secondary-btn" onClick={() => setPanel(null)}>{t('रद्द करा', 'Cancel')}</button>
                  <button className="primary-btn" disabled={saving}>{saving ? t('जतन होत आहे...', 'Saving...') : t('जतन करा', 'Save')}</button>
                </div>
              </form>
            )}

            {panel === 'notifications' && (
              <div className="toggle-list">
                {(['weather', 'market', 'pest', 'sms'] as const).map(k => (
                  <label key={k}>
                    <span>{k}</span>
                    <input type="checkbox" checked={prefs[k]} onChange={e => setPrefs(p => ({ ...p, [k]: e.target.checked }))} />
                  </label>
                ))}
                <div className="modal-actions">
                  <button type="button" className="primary-btn" onClick={() => { setPanel(null); setMessage(t('सूचना प्राधान्ये जतन केली.', 'Preferences saved.')) }}>
                    {t('जतन करा', 'Save')}
                  </button>
                </div>
              </div>
            )}

            {panel === 'account' && (
              <div className="account-actions">
                <button
                  type="button"
                  onClick={() => {
                    const blob = new Blob([JSON.stringify(user, null, 2)], { type: 'application/json' })
                    const url = URL.createObjectURL(blob)
                    const a = document.createElement('a')
                    a.href = url
                    a.download = 'farmer-connect-profile.json'
                    a.click()
                    URL.revokeObjectURL(url)
                  }}
                >
                  {t('माझा डेटा डाउनलोड करा (JSON)', 'Export My Data (JSON)')}
                </button>
                <button type="button" onClick={() => void logout()} style={{ color: 'var(--red)', borderColor: 'var(--red)' }}>
                  {t('लॉगआउट करा', 'Sign Out')}
                </button>
              </div>
            )}
          </section>
        </div>
      )}
    </div>
  )
}
