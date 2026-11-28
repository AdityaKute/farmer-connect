import { useAuth } from '../../../auth/AuthContext'
import { Icon } from '../../../components/AppIcons'
import { Badge, Card, SectionTitle } from '../../../components/ui'
import { useState } from 'react'

export function AgentProfile() {
  const {user}=useAuth()
  const [edit,setEdit]=useState(false)
  const [name,setName]=useState(user?.name||'सुनील खरात')
  const [message,setMessage]=useState('')
  return <div className="content narrow-content"><div className="page-heading"><div><p className="eyebrow">खाते आणि प्राधान्ये</p><h1>माझे प्रोफाइल</h1></div><button className="secondary-btn" onClick={()=>setEdit(true)}>संपादित करा</button></div><Card className="profile-card"><div className="avatar">सु</div><div><h2>{name}</h2><p>{user?.mobile||''} · क्षेत्रीय अधिकारी प्रोफाइल</p><Badge tone="green"><Icon name="check" size={13}/> सत्यापित खाते</Badge></div></Card><div className="profile-grid"><Card><SectionTitle title="वैयक्तिक माहिती"/><div className="info-row"><span>फोन</span><b>{user?.mobile||''}</b></div><div className="info-row"><span>राज्य</span><b>महाराष्ट्र</b></div><div className="info-row"><span>भाषा</span><b>मराठी</b></div></Card><Card><SectionTitle title="नियुक्त क्षेत्र"/><div className="info-row"><span>तालुका</span><b>राहुरी</b></div><div className="info-row"><span>जिल्हा</span><b>अहमदनगर</b></div><div className="info-row"><span>बाजार</span><b>राहुरी एपीएमसी</b></div></Card></div>{message&&<p className="profile-message" role="status">{message}</p>}
  {edit&&<div className="modal-backdrop" onMouseDown={event=>{if(event.target===event.currentTarget)setEdit(false)}}><section className="modal-card" role="dialog" aria-modal="true"><div className="modal-head"><h2>शेतसहकारी माहिती संपादित करा</h2><button type="button" onClick={()=>setEdit(false)} aria-label="बंद करा"><Icon name="close"/></button></div><form className="modal-form" onSubmit={event=>{event.preventDefault();setEdit(false);setMessage('प्रोफाइल जतन केली.')}}><label><span>नाव</span><input value={name} onChange={event=>setName(event.target.value)} required/></label><label><span>फोन</span><input value={user?.mobile||''} disabled/></label><div className="modal-actions"><button type="button" className="secondary-btn" onClick={()=>setEdit(false)}>रद्द करा</button><button className="primary-btn">जतन करा</button></div></form></section></div>}
  </div>
}
