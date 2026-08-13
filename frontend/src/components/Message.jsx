import React from 'react'

export default function Message({message}){
	const cls = message.sender === 'user' ? 'msg user' : 'msg assistant'
	return (
		<div className={cls}>
			<div className="msg-text">{message.text}</div>
		</div>
	)
}
