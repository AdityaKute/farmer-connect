import { Icon } from '../../../components/AppIcons'
import { Badge, Card, SectionTitle } from '../../../components/ui'
import { useAuth } from '../../../auth/AuthContext'
import { useNavigate } from 'react-router-dom'
import { useState } from 'react'

export function FarmerDashboard() {
  const { user } = useAuth()
  const navigate = useNavigate()
  const [locationOpen,setLocationOpen] = useState(false)
  const [location,setLocation] = useState('राहुरी, अहमदनगर')
  const firstName = user?.name?.split(' ')[0] || 'वापरकर्ता'
  return (
    <div className="content">
      <div className="welcome-row">
        <div><p className="eyebrow">शुभ सकाळ</p><h1>नमस्कार, {firstName}!</h1><p className="muted"><Icon name="pin" size={16}/> {location} · बुधवार, २४ जुलै</p></div>
        <button className="location-pill" type="button" onClick={()=>setLocationOpen(true)}><Icon name="pin" size={17}/> माझे गाव <Icon name="chevron" size={14}/></button>
      </div>
      <Card className="weather-card">
        <div className="weather-now"><div className="weather-icon"><Icon name="cloud" size={32}/></div><div><p>आजचे हवामान</p><strong>28°</strong><span>ढगाळ</span></div></div>
        <div className="weather-grid"><div><span>पावसाची शक्यता</span><b>68%</b></div><div><span>आर्द्रता</span><b>74%</b></div><div><span>वारा</span><b>12 km/h</b></div></div>
        <div className="weather-note"><Icon name="alert" size={18}/><span><b>पावसाचा अंदाज:</b> आज सायंकाळी ४ नंतर मध्यम पाऊस अपेक्षित.</span></div>
      </Card>
      <div className="quick-grid">
        {[
          ['market','बाजार भाव','आजचे दर पहा','mint'],
          ['alert','पीक सूचना','२ नवीन सूचना','amber'],
          ['seed','निविष्ठा','साठा उपलब्ध','blue'],
          ['scheme','सरकारी योजना','३ नवीन योजना','purple'],
        ].map(([icon,title,sub,color]) => <button className="quick-card" key={title} type="button" onClick={()=>navigate(title==='बाजार भाव'?'/farmer/market':title==='पीक सूचना'?'/farmer/updates':'/farmer/updates')}>
          <span className={`quick-icon ${color}`}><Icon name={icon as never}/></span><span><b>{title}</b><small>{sub}</small></span><Icon name="chevron" size={16}/>
        </button>)}
      </div>
      <div className="dashboard-grid">
        <div><SectionTitle title="जवळचे बाजार भाव" action="सर्व बाजार" onAction={()=>navigate('/farmer/market')}/><Card className="market-list">
          {[
            ['सोयाबीन','राहुरी एपीएमसी','₹४,८६०','+२.४%'],
            ['कांदा','नगर एपीएमसी','₹२,१५०','+१.८%'],
            ['बाजरी','श्रीरामपूर एपीएमसी','₹२,४१०','-०.६%'],
          ].map((item,i)=><div className="market-row" key={item[0]}><div className={`crop crop-${i}`}><Icon name="leaf"/></div><div className="market-name"><b>{item[0]}</b><span>{item[1]}</span></div><div className="market-price"><b>{item[2]}</b><span className={item[3][0]==='+'?'up':'down'}>{item[3]}</span></div></div>)}
          <div className="verified"><Icon name="check" size={15}/> महाराष्ट्र राज्य कृषी पणन मंडळ · २० मि. पूर्वी</div>
        </Card></div>
        <div><SectionTitle title="सोयाबीन भाव कल" action="तपशील" onAction={()=>navigate('/farmer/market')}/><Card><div className="chart"><div className="chart-head"><div><b>₹4,860</b><span>/ क्विंटल</span></div><Badge tone="green">↑ 6.2%</Badge></div><div className="bars">{[38,46,42,57,53,68,76].map((height,i)=><div className="bar-wrap" key={i}><div className="bar" style={{height:`${height}%`}}/><span>{['सोम','मंगळ','बुध','गुरु','शुक्र','शनि','आज'][i]}</span></div>)}</div></div></Card></div>
      </div>
      <SectionTitle title="तुमच्या परिसरातील अपडेट्स" action="सर्व अपडेट्स" onAction={()=>navigate('/farmer/updates')}/>
      <div className="updates-grid">
        <Card className="update-card urgent"><div className="update-top"><Badge tone="red">तातडीची सूचना</Badge><span>१ तासापूर्वी</span></div><h3>सोयाबीनवर चक्री भुंगा आढळला</h3><p>राहुरी तालुक्यातील ३ गावांत प्रादुर्भाव. पिकांची त्वरित पाहणी करा.</p><div className="update-foot"><span><Icon name="pin" size={15}/> ८ किमी परिसर</span><button onClick={()=>navigate('/farmer/updates')}>उपाय पहा</button></div></Card>
        <Card className="update-card"><div className="update-top"><Badge tone="blue">पाणी उपलब्धता</Badge><span>३ तासांपूर्वी</span></div><h3>मुळा उजवा कालवा उद्या सुरू</h3><p>सकाळी ६ ते रात्री ८ वाजेपर्यंत सिंचनासाठी पाणी सोडण्यात येईल.</p><div className="update-foot"><span><Icon name="pin" size={15}/> राहुरी विभाग</span><button onClick={()=>navigate('/farmer/updates')}>तपशील</button></div></Card>
      </div>
      <Card className="ai-banner"><div className="ai-orb"><Icon name="ai" size={28}/></div><div><p>कृषी एआई सहाय्यक</p><h3>शेतीविषयी काहीही विचारा</h3><span>तुमचे पीक, हवामान आणि स्थानानुसार उत्तर मिळवा.</span></div><button className="primary-btn" type="button" onClick={()=>navigate('/farmer/ai')}>प्रश्न विचारा <Icon name="arrow" size={17}/></button></Card>
      {locationOpen && <div className="modal-backdrop" onMouseDown={event=>{if(event.target===event.currentTarget)setLocationOpen(false)}}><section className="modal-card" role="dialog" aria-modal="true"><div className="modal-head"><h2>माझे गाव निवडा</h2><button type="button" onClick={()=>setLocationOpen(false)} aria-label="बंद करा"><Icon name="close"/></button></div><div className="location-options">{['राहुरी, अहमदनगर','संगमनेर, अहमदनगर','नेवासा, अहमदनगर','श्रीरामपूर, अहमदनगर'].map(item=><button type="button" className={location===item?'selected':''} key={item} onClick={()=>{setLocation(item);setLocationOpen(false)}}>{item}</button>)}</div></section></div>}
    </div>
  )
}
