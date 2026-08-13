export async function getProfile(){
  const res = await fetch('/api/profile/')
  if(!res.ok) return null
  return res.json()
}

export async function saveProfile(profile){
  const res = await fetch('/api/profile/', {method:'POST', headers:{'Content-Type':'application/json'}, body: JSON.stringify(profile)})
  return res.json()
}
