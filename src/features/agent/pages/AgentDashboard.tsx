import { useNavigate } from 'react-router-dom'
import { Icon } from '../../../components/AppIcons'
import { Badge, Card, SectionTitle } from '../../../components/ui'

export function AgentDashboard() {
  const navigate = useNavigate()
  return <div className="content">
    <div className="welcome-row">
      <div><p className="eyebrow">बुधवार, २४ जुलै</p><h1>नमस्कार, सुनील!</h1><p className="muted"><Icon name="pin" size={16}/> नियुक्त क्षेत्र: राहुरी तालुका</p></div>
      <button className="primary-btn" onClick={()=>navigate('/agent/reports/new')}><Icon name="submit" size={17}/> नवीन अहवाल</button>
    </div>
    <div className="stat-grid agent-stats">
      {[
        ['आजची कामे','८','tasks','blue'],
        ['पूर्ण','५','check','green'],
        ['प्रलंबित','३','clock','amber'],
        ['कामगिरी','९२%','arrow','purple'],
      ].map(x=><Card className="stat-card" key={x[0]}><span className={`quick-icon ${x[3]}`}><Icon name={x[2] as never}/></span><div><small>{x[0]}</small><strong>{x[1]}</strong></div></Card>)}
    </div>
    <div className="dashboard-grid agent-layout">
      <div>
        <SectionTitle title="आजची कामे" action="सर्व कामे" onAction={()=>navigate('/agent/tasks')}/>
        <Card className="task-list">
          {[
            ['10:30','राहुरी एपीएमसी बाजार भाव','उच्च प्राधान्य','राहुरी बाजार समिती','red'],
            ['12:00','सोयाबीन पीक स्थिती','नियमित','तांभेरे गाव','blue'],
            ['15:00','खत साठा पडताळणी','नियमित','वांबोरी','gray'],
          ].map(task=><div className="task" key={task[1]}>
            <div className="task-time"><Icon name="clock" size={16}/>{task[0]}</div>
            <div className="task-main"><div><h3>{task[1]}</h3><p><Icon name="pin" size={14}/>{task[3]}</p></div><Badge tone={task[4] as 'red'|'blue'|'gray'}>{task[2]}</Badge></div>
            <button className="small-btn" onClick={()=>navigate('/agent/reports/new')}>सुरू करा <Icon name="chevron" size={14}/></button>
          </div>)}
        </Card>
      </div>
      <div>
        <SectionTitle title="साप्ताहिक प्रगती"/>
        <Card className="progress-card">
          <div className="score-ring"><span>९२<small>%</small></span></div>
          <h3>उत्कृष्ट कामगिरी</h3>
          <p>या आठवड्यात २४ पैकी २२ अहवाल मंजूर</p>
          <div className="progress-row"><span>वेळेवर पूर्ण</span><b>९६%</b></div>
          <div className="progress-row"><span>अचूकता</span><b>९४%</b></div>
        </Card>
      </div>
    </div>
    <SectionTitle title="अलीकडील सबमिशन"/>
    <Card className="table-card">
      <div className="data-table">
        <div className="table-head"><span>अहवाल</span><span>स्थान</span><span>वेळ</span><span>स्थिती</span></div>
        {[
          ['कांदा बाजार भाव','राहुरी एपीएमसी','आज, ९:२०','मंजूर'],
          ['पाणी उपलब्धता','तांभेरे','काल, १६:४०','तपासणीत'],
          ['कीड प्रादुर्भाव','देवळाली','काल, १२:१५','मंजूर'],
        ].map((row,i)=><div className="table-row" key={row[0]}><b>{row[0]}</b><span>{row[1]}</span><span>{row[2]}</span><Badge tone={i===1?'amber':'green'}>{row[3]}</Badge></div>)}
      </div>
    </Card>
  </div>
}
