export async function callWebPlugin(url){
  const res = await fetch('/api/plugins/web', {method:'POST', headers:{'Content-Type':'application/json'}, body: JSON.stringify({url})})
  if(!res.ok) throw new Error(await res.text())
  return res.json()
}
