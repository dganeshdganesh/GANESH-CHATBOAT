import React, {useState} from 'react'

export default function SearchBar(){
  const [q, setQ] = useState('')
  function handleSearch(e){
    e.preventDefault()
    // placeholder: implement search over conversations
    alert('Search for: ' + q)
  }
  return (
    <form className="searchbar" onSubmit={handleSearch}>
      <input value={q} onChange={e=>setQ(e.target.value)} placeholder="Search chats..." />
      <button type="submit">Search</button>
    </form>
  )
}
