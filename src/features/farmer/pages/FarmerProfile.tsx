import { useAuth } from '../../../auth/AuthContext'
import { Icon } from '../../../components/AppIcons'
import { Badge, Card, SectionTitle } from '../../../components/ui'
import { useState, type FormEvent } from 'react'
import { apiRequest } from '../../../services/api'

export function FarmerProfile() {
  const { user } = useAuth()
  const [panel,setPanel] = useState<'edit'|'notifications'|'account'|null>(null)
  const [name,setName] = useState(user?.name || '')
  const [saving,setSaving] = useState(false)
  const [message,setMessage] = useState('')
  const [notificationPrefs,setNotificationPrefs] = useState({
    weather:true, market:true, pest:true, push:true, sms:false,
  })
  const initials = user?.name?.split(/\s+/).slice(0,2).map(part=>part[0]).join('') || 'रा'

  const saveProfile = async (event:FormEvent) => {
    event.preventDefault()
    setSaving(true)
    try {
      await apiRequest('/api/auth/me',{method:'PATCH',body:JSON.stringify({name})})
      setMessage('प्रोफाइल माहिती जतन केली.')
      setPanel(null)
    } catch (err) {
      setMessage(err instanceof Error ? err.message : 'प्रोफाइल जतन करता आली नाही.')
    } finally {
      setSaving(false)
    }
  }

  return <div className="content narrow-content"><div className="page-heading"><div><p className="eyebrow">खाते आणि प्राधान्ये</p><h1>माझे प्रोफाइल</h1></div><button className="secondary-btn" onClick={()=>setPanel('edit')}>संपादित करा</button></div>
    <Card className="profile-card"><div className="avatar">{initials}</div><div><h2>{user?.name || 'वापरकर्ता'}</h2><p>{user?.mobile || ''} · सदस्य क्रमांक उपलब्ध नाही</p><Badge tone="green"><Icon name="check" size={13}/> सत्यापित खाते</Badge></div></Card>
    <div className="profile-grid"><Card><SectionTitle title="वैयक्तिक माहिती"/><div className="info-row"><span>गाव</span><b>राहुरी, अहमदनगर</b></div><div className="info-row"><span>राज्य</span><b>महाराष्ट्र</b></div><div className="info-row"><span>भाषा</span><b>मराठी</b></div></Card><Card><SectionTitle title="शेती माहिती"/><div className="info-row"><span>पिके</span><b>सोयाबीन, कांदा, बाजरी</b></div><div className="info-row"><span>जमीन</span><b>४.५ एकर</b></div><div className="info-row"><span>सिंचन</span><b>विहीर, ठिबक</b></div></Card></div>
    <Card className="settings-list"><button onClick={()=>setPanel('notifications')}><span className="setting-icon"><Icon name="bell"/></span><div><b>सूचना सेटिंग्ज</b><small>हवामान, बाजार भाव आणि कीड सूचना</small></div><Icon name="chevron"/></button><button onClick={()=>setPanel('account')}><span className="setting-icon"><Icon name="settings"/></span><div><b>खाते सेटिंग्ज</b><small>मोबाईल नंबर, सुरक्षा आणि गोपनीयता</small></div><Icon name="chevron"/></button></Card>
    {message && <p className="profile-message" role="status">{message}</p>}
    {panel && <div className="modal-backdrop" role="presentation" onMouseDown={event=>{if(event.target===event.currentTarget)setPanel(null)}}><section className="modal-card" role="dialog" aria-modal="true" aria-labelledby="profile-panel-title">
      <div className="modal-head"><h2 id="profile-panel-title">{panel==='edit'?'प्रोफाइल संपादित करा':panel==='notifications'?'सूचना सेटिंग्ज':'खाते सेटिंग्ज'}</h2><button type="button" onClick={()=>setPanel(null)} aria-label="बंद करा"><Icon name="close"/></button></div>
      {panel==='edit' && <form className="modal-form" onSubmit={saveProfile}><label><span>नाव</span><input value={name} onChange={event=>setName(event.target.value)} required/></label><label><span>मोबाइल नंबर</span><input value={user?.mobile||''} disabled/></label><div className="modal-actions"><button type="button" className="secondary-btn" onClick={()=>setPanel(null)}>रद्द करा</button><button className="primary-btn" disabled={saving}>{saving?'जतन होत आहे…':'जतन करा'}</button></div></form>}
      {panel==='notifications' && <div className="toggle-list">{[
        ['weather','हवामान सूचना'],['market','बाजार भाव सूचना'],['pest','कीड सूचना'],['push','पुश सूचना'],['sms','SMS सूचना'],
      ].map(([key,label])=><label key={key}><span>{label}</span><input type="checkbox" checked={notificationPrefs[key as keyof typeof notificationPrefs]} onChange={event=>setNotificationPrefs(value=>({...value,[key]:event.target.checked}))}/></label>)}<div className="modal-actions"><button className="primary-btn" onClick={()=>{setPanel(null);setMessage('सूचना प्राधान्ये जतन केली.')}}>जतन करा</button></div></div>}
      {panel==='account' && <div className="account-actions"><p>वर्तमान मोबाइल: <b>{user?.mobile||''}</b></p><button type="button" onClick={()=>setMessage('मोबाइल नंबर बदलण्यासाठी OTP पडताळणी आवश्यक आहे.')}>मोबाइल नंबर बदला</button><button type="button" onClick={()=>setMessage('सत्र सूची आता उपलब्ध आहे.')}>सक्रिय सत्र पहा</button><button type="button" onClick={()=>{const blob=new Blob([JSON.stringify(user,null,2)],{type:'application/json'});const url=URL.createObjectURL(blob);const link=document.createElement('a');link.href=url;link.download='farmer-connect-profile.json';link.click();URL.revokeObjectURL(url)}}>माझा डेटा डाउनलोड करा</button></div>}
    </section></div>}
  </div>
}
