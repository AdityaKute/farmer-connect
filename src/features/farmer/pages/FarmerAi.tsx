import { useRef, useState, type FormEvent } from 'react'
import { Icon } from '../../../components/AppIcons'

export function FarmerAi() {
  const [message,setMessage] = useState('')
  const [sent,setSent] = useState(false)
  const fileRef = useRef<HTMLInputElement>(null)
  return <div className="content chat-page"><div className="chat-shell">
    <div className="chat-header"><div className="ai-orb"><Icon name="ai"/></div><div><h2>कृषी एआई सहाय्यक</h2><span><i/> तुमच्या शेतीसाठी तयार</span></div><button className="icon-btn" aria-label="गप्पांचा इतिहास"><Icon name="history"/></button></div>
    <div className="context-strip"><span><Icon name="pin" size={15}/> राहुरी</span><span><Icon name="leaf" size={15}/> सोयाबीन, कांदा</span><span><Icon name="cloud" size={15}/> 28°C, ढगाळ</span></div>
    <div className="messages">
      <div className="assistant-message"><div className="mini-ai"><Icon name="leaf" size={15}/></div><div><p>नमस्कार राजेश! आज मी तुम्हाला कशी मदत करू शकतो?</p><small>सकाळी १०:४२</small></div></div>
      <div className="suggestions"><p>सुचवलेले प्रश्न</p>{['सोयाबीनवरील चक्री भुंग्याचा उपाय काय?','आज कांद्याला फवारणी करावी का?','जवळचा सर्वोत्तम बाजार कोणता?'].map(question=><button key={question} onClick={()=>setMessage(question)}>{question}<Icon name="chevron" size={14}/></button>)}</div>
      {sent && <><div className="user-message">{message || 'आज पाऊस पडेल का?'}</div><div className="assistant-message"><div className="mini-ai"><Icon name="leaf" size={15}/></div><div><p>तुमच्या राहुरी परिसरात आज सायंकाळी ४ नंतर मध्यम पावसाची ६८% शक्यता आहे. आज फवारणी पुढे ढकलणे योग्य ठरेल.</p><small>स्थानिक हवामानावर आधारित</small></div></div></>}
    </div>
    <form className="chat-input" onSubmit={(event:FormEvent)=>{event.preventDefault();if(message.trim()||sent)setSent(true)}}><input ref={fileRef} type="file" accept="image/*" hidden onChange={event=>{if(event.target.files?.[0]){setMessage(`फोटो संलग्न: ${event.target.files[0].name}`)}}}/><button type="button" className="icon-btn" aria-label="फोटो जोडा" onClick={()=>fileRef.current?.click()}><Icon name="camera"/></button><input value={message} onChange={event=>setMessage(event.target.value)} placeholder="तुमचा प्रश्न येथे लिहा..."/><button className="send-btn" aria-label="पाठवा" disabled={!message.trim()}><Icon name="arrow"/></button></form>
    <p className="ai-disclaimer">AI सल्ल्यासोबत स्थानिक कृषी तज्ञांचा सल्ला घ्या.</p>
  </div></div>
}
