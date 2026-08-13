import React, { useState, useEffect, useRef } from 'react'
import Message from './Message'
import MessageInput from './MessageInput'
import PluginPanel from './PluginPanel'

export default function ChatWindow(){
  const [messages, setMessages] = useState([])
  const containerRef = useRef()

  useEffect(()=>{
    // scroll to bottom on new messages
    if(containerRef.current){
      containerRef.current.scrollTop = containerRef.current.scrollHeight
    }
  }, [messages])

  function handleSend(text){
    const userMsg = {id: Date.now(), sender: 'user', text}
    setMessages(prev => [...prev, userMsg])
    // placeholder for assistant reply
    setMessages(prev => [...prev, {id: Date.now()+1, sender:'assistant', text: 'Thinking...'}])
  }

  return (
    <div className="chat-container">
      <div className="chat-main">
        <div className="messages" ref={containerRef}>
          {messages.map(m => <Message key={m.id} message={m} />)}
        </div>
        <MessageInput onSend={handleSend} />
      </div>
      <aside className="chat-plugins">
        <PluginPanel />
      </aside>
    </div>
  )
}
