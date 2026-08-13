import React from 'react'
import './Sidebar.css'

export default function Sidebar({ onNewChat }) {
  return (
    <aside className="sidebar">
      <div className="sidebar-topbar">
        <button type="button" className="menu-ellipsis" aria-label="More options">⋮</button>
      </div>

      <div className="sidebar-search">
        <input type="text" placeholder="Search chats..." />
      </div>

      <div className="sidebar-menu">
        <div className="menu-popup">
          <button type="button" className="menu-link" onClick={onNewChat}>New Chat</button>
          <button type="button" className="menu-link">Export</button>
        </div>
      </div>
    </aside>
  )
}
