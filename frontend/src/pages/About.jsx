import React, {useEffect, useState} from 'react'
import {getProfile, saveProfile} from '../services/profileApi'

const CHATGPT_LANGS = {
  frontend: ['JavaScript', 'TypeScript', 'React', 'HTML', 'CSS'],
  backend: ['Python', 'Go', 'Java', 'Node.js', 'SQL'],
}

export default function About(){
  const defaultProfile = {
    name: 'Ganesh',
    education: 'Diploma in CSE at Akshaya Polytechnic, now pursuing B.Tech in CSE with Cyber Security in Bangalore',
    skills: ['Cyber Security', 'CSE', 'Python', 'JavaScript', 'DevOps']
  }

  const [profile, setProfile] = useState(defaultProfile)
  const [editing, setEditing] = useState(false)

  useEffect(()=>{(async ()=>{
    const p = await getProfile()
    if(p && Object.keys(p).length) setProfile(p)
    else setProfile(defaultProfile)
  })()},[])

  async function handleSave(){
    await saveProfile(profile)
    setEditing(false)
  }

  return (
    <div className="about-page" style={{padding:16}}>
      <h2>About You</h2>
      {!editing ? (
        <div>
          <p><strong>Name:</strong> {profile.name || '—'}</p>
          <p><strong>Education:</strong> {profile.education || '—'}</p>
          <p><strong>Skills:</strong> {(profile.skills||[]).join(', ') || '—'}</p>
          <button onClick={()=>setEditing(true)}>Edit Profile</button>
        </div>
      ) : (
        <div>
          <label>Name<br/><input value={profile.name} onChange={e=>setProfile({...profile, name:e.target.value})} /></label>
          <label>Education<br/><input value={profile.education} onChange={e=>setProfile({...profile, education:e.target.value})} /></label>
          <label>Skills (comma separated)<br/><input value={(profile.skills||[]).join(', ')} onChange={e=>setProfile({...profile, skills: e.target.value.split(',').map(s=>s.trim())})} /></label>
          <div style={{marginTop:8}}>
            <button onClick={handleSave}>Save</button>
            <button onClick={()=>setEditing(false)}>Cancel</button>
          </div>
        </div>
      )}

      <h3 style={{marginTop:20}}>Languages/Technologies ChatGPT commonly uses</h3>
      <p><strong>Frontend:</strong> {CHATGPT_LANGS.frontend.join(', ')}</p>
      <p><strong>Backend:</strong> {CHATGPT_LANGS.backend.join(', ')}</p>

      <h3 style={{marginTop:20}}>Profile suggestion (yours)</h3>
      <p>
        Hi Ganesh — I am from Kallambella. I am a Diploma student in CSE at Akshaya Polytechnic,
        and I am now studying B.Tech in Computer Science and Engineering with a focus on Cyber Security in Bangalore.
      </p>
    </div>
  )
}
