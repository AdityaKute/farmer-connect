import { useState, type FormEvent } from 'react'
import { Icon } from '../../../components/AppIcons'
import { Badge, Card, SectionTitle } from '../../../components/ui'
import { apiRequest } from '../../../services/api'
import { useRef } from 'react'

export function AgentSubmit() {
  const [submitted,setSubmitted] = useState(false)
  const [error,setError] = useState('')
  const [crop,setCrop] = useState('सोयाबीन')
  const [market,setMarket] = useState('राहुरी एपीएमसी')
  const [minimum,setMinimum] = useState('४,६२०')
  const [maximum,setMaximum] = useState('५,०८०')
  const [average,setAverage] = useState('४,८६०')
  const [arrivals,setArrivals] = useState('१,२४०')
  const [demand,setDemand] = useState('जास्त')
  const [notes,setNotes] = useState('')
  const [attachmentName,setAttachmentName] = useState('')
  const fileRef = useRef<HTMLInputElement>(null)
  const submit = async (event:FormEvent) => {
    event.preventDefault()
    setError('')
    try {
      await apiRequest('/api/agent/reports',{method:'POST',body:JSON.stringify({type:'MARKET_RATE',title:'सोयाबीन बाजार भाव',description:'राहुरी एपीएमसी येथील सोयाबीन आवक आणि सरासरी दर.',location:'राहुरी एपीएमसी',minimumPrice:4620,maximumPrice:5080,averagePrice:4860})})
      setSubmitted(true)
    } catch (err) { setError(err instanceof Error ? err.message : 'अहवाल पाठवता आला नाही') }
  }
  const saveDraft = () => {
    localStorage.setItem('agent-report-draft',JSON.stringify({crop,market,minimum,maximum,average,arrivals,demand,notes,attachmentName}))
    setError('मसुदा या उपकरणावर जतन केला.')
  }
  return <div className="content narrow-content"><div className="page-heading"><div><p className="eyebrow">नवीन माहिती नोंदवा</p><h1>बाजार भाव अहवाल</h1></div><Badge tone="amber">मसुदा</Badge></div>
    {submitted ? <Card className="success-state"><span><Icon name="check" size={38}/></span><h2>अहवाल पाठवला!</h2><p>तुमचा अहवाल पडताळणीसाठी पाठवला आहे.</p><button className="primary-btn" onClick={()=>setSubmitted(false)}>नवीन अहवाल</button></Card> :
    <form onSubmit={submit}><Card className="form-card"><SectionTitle title="बाजार आणि पीक"/><div className="form-grid"><label className="field"><span>बाजार / एपीएमसी *</span><select value={market} onChange={event=>setMarket(event.target.value)}><option>राहुरी एपीएमसी</option><option>अहमदनगर एपीएमसी</option><option>श्रीरामपूर एपीएमसी</option></select></label><label className="field"><span>पीक *</span><select value={crop} onChange={event=>setCrop(event.target.value)}><option>सोयाबीन</option><option>कांदा</option><option>बाजरी</option></select></label></div><SectionTitle title="आजचे दर"/><div className="form-grid three"><label className="field"><span>किमान दर *</span><input value={minimum} onChange={event=>setMinimum(event.target.value)}/></label><label className="field"><span>कमाल दर *</span><input value={maximum} onChange={event=>setMaximum(event.target.value)}/></label><label className="field"><span>सरासरी दर *</span><input value={average} onChange={event=>setAverage(event.target.value)}/></label></div><div className="form-grid"><label className="field"><span>आवक (क्विंटल)</span><input value={arrivals} onChange={event=>setArrivals(event.target.value)}/></label><label className="field"><span>मागणी</span><select value={demand} onChange={event=>setDemand(event.target.value)}><option>जास्त</option><option>सामान्य</option><option>कमी</option></select></label></div><SectionTitle title="पुरावा आणि माहिती"/><input ref={fileRef} type="file" accept="image/jpeg,image/png" hidden onChange={event=>setAttachmentName(event.target.files?.[0]?.name||'')}/><button type="button" className="upload-box" onClick={()=>fileRef.current?.click()}><span><Icon name="camera" size={26}/></span><b>{attachmentName||'बाजार फलकाचा फोटो जोडा'}</b><small>JPG किंवा PNG · कमाल 5 MB</small></button><label className="field full"><span>अतिरिक्त नोंद</span><textarea value={notes} onChange={event=>setNotes(event.target.value)} placeholder="गुणवत्ता, मागणी किंवा बाजार परिस्थितीबद्दल लिहा..."/></label></Card>{error&&<p className="muted" style={{color:error.includes('जतन')?'var(--green-700)':'var(--red)',margin:'10px 0'}}>{error}</p>}<div className="form-actions"><button type="button" className="secondary-btn" onClick={saveDraft}>मसुदा जतन करा</button><button className="primary-btn">पडताळणीसाठी पाठवा <Icon name="submit" size={17}/></button></div></form>}
  </div>
}
