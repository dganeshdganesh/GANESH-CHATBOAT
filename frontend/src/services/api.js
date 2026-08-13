export async function sendMessage(text){
  const res = await fetch('/api/chat/', {method:'POST', body: JSON.stringify({text}), headers:{'Content-Type':'application/json'}})
  return res.json()
}
