import React from 'react'

export default function Header(){
	return (
		<header className="app-header">
			<div className="app-header-left">
				<button className="nav-btn" onClick={()=>window.location.hash = '#/chat'}>Chat</button>
				<button className="nav-btn" onClick={()=>window.location.hash = '#/about'}>About</button>
			</div>
			<h1 className="app-title">Ganesh Chatbot</h1>
			<div className="app-header-right">
				<button className="icon-menu" aria-label="More options">⋮</button>
			</div>
		</header>
	)
}
