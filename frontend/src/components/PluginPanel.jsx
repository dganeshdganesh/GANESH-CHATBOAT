import React, {useState} from 'react'
import {callWebPlugin} from '../services/pluginApi'

export default function PluginPanel(){
  const [url, setUrl] = useState('')
  const [result, setResult] = useState(null)

  async function runWeb(){
    setResult('loading')
    try{
      const res = await callWebPlugin(url)
      setResult(res.content)
    }catch(e){
      setResult('error: ' + e.message)
    }
  }

  return (
    <div className="plugin-panel">
      <h4>Plugins</h4>
      <div>
        <input placeholder="https://example.com" value={url} onChange={e=>setUrl(e.target.value)} />
        <button onClick={runWeb}>Fetch</button>
      </div>
      <div className="plugin-result">{result}</div>
    </div>
  )
}
