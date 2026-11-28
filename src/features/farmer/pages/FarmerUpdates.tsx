import { Icon } from '../../../components/AppIcons'
import { Badge, Card } from '../../../components/ui'
import { useState } from 'react'

export function FarmerUpdates() {
  const [category,setCategory] = useState('सर्व')
  const [query,setQuery] = useState('')
  const [detail,setDetail] = useState<(typeof cards)[number]|null>(null)
  const categories = ['सर्व','हवामान','पीक','रोग व कीड','पाणी','बातम्या','निविष्ठा']
  const cards = [
    ['red','रोग व कीड','सोयाबीनवर चक्री भुंगा आढळला','राहुरी तालुक्यातील तीन गावांमध्ये प्रादुर्भाव नोंदवला. शेताची पाहणी करून पिवळे चिकट सापळे लावा.','१ तासापूर्वी','alert'],
    ['blue','पाणी','मुळा उजवा कालवा उद्या सुरू','उद्या सकाळी ६ ते रात्री ८ वाजेपर्यंत सिंचनासाठी आवर्तन सोडण्यात येईल.','३ तासांपूर्वी','cloud'],
    ['amber','हवामान','पुढील ४८ तासांत मध्यम पाऊस','अहमदनगर जिल्ह्यात विजांच्या कडकडाटासह पावसाचा अंदाज. फवारणी पुढे ढकला.','५ तासांपूर्वी','cloud'],
    ['green','निविष्ठा','युरिया आणि DAP साठा उपलब्ध','राहुरी कृषी सेवा केंद्रात नवीन साठा उपलब्ध झाला आहे. आधार कार्ड सोबत आणा.','काल','seed'],
  ] as const
  return <div className="content">
    <div className="page-heading"><div><p className="eyebrow">स्थानिक आणि सत्यापित</p><h1>कृषी अपडेट्स</h1></div><label className="search-box"><Icon name="search" size={18}/><input value={query} onChange={event=>setQuery(event.target.value)} placeholder="अपडेट शोधा..."/></label></div>
    <div className="chips">{categories.map(item=><button className={category===item?'active':''} key={item} onClick={()=>setCategory(item)}>{item}</button>)}</div>
    <div className="feed">{cards.filter(item=>(category==='सर्व'||item[1]===category)&&`${item[2]} ${item[3]}`.toLowerCase().includes(query.toLowerCase())).map(item=><Card className="feed-card" key={item[2]}><div className={`feed-visual visual-${item[0]}`}><Icon name={item[5]} size={30}/></div><div className="feed-body"><div><Badge tone={item[0]}>{item[1]}</Badge><span className="time">{item[4]}</span></div><h3>{item[2]}</h3><p>{item[3]}</p><div className="feed-meta"><span><Icon name="pin" size={15}/> राहुरी, अहमदनगर</span><button onClick={()=>setDetail(item)}>पूर्ण वाचा <Icon name="chevron" size={14}/></button></div></div></Card>)}</div>
    {detail&&<div className="modal-backdrop" onMouseDown={event=>{if(event.target===event.currentTarget)setDetail(null)}}><section className="modal-card" role="dialog" aria-modal="true"><div className="modal-head"><h2>{detail[2]}</h2><button type="button" onClick={()=>setDetail(null)} aria-label="बंद करा"><Icon name="close"/></button></div><Badge tone={detail[0]}>{detail[1]}</Badge><p style={{marginTop:'14px',lineHeight:'1.7'}}>{detail[3]}</p><p className="muted" style={{marginTop:'12px'}}><Icon name="pin" size={15}/> राहुरी, अहमदनगर · {detail[4]}</p></section></div>}
  </div>
}
