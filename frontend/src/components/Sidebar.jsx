import React from 'react'
import SearchBar from './SearchBar'

export default function Sidebar(){
	return (
		<aside className="sidebar">
			<SearchBar />
			<div className="sidebar-actions">
				<button>New Chat</button>
				<button>Export</button>
			</div>
		</aside>
	)
}
