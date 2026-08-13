import React, { useState } from 'react'
import Sidebar from '../components/Sidebar/Sidebar'
import ChatWindow from '../components/Chat/ChatWindow'
import Header from '../components/Header'

export default function Chat() {
  const [chatKey, setChatKey] = useState(0)

  return (
    <div className="app-root">
      <Header />
      <div className="app-body">
        <Sidebar onNewChat={() => setChatKey((prev) => prev + 1)} />
        <ChatWindow key={chatKey} />
      </div>
    </div>
  )
}
