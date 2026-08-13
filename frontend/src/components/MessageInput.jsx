import React, { useState } from 'react'
import { sendMessage } from '../services/api'

export default function MessageInput({onSend}){
	const [text, setText] = useState('')
	const [loading, setLoading] = useState(false)

	async function handleSubmit(e){
		e.preventDefault()
		if(!text.trim()) return
		onSend(text)
		setLoading(true)
		try{
			await sendMessage(text)
		}catch(err){
			console.error(err)
		}finally{
			setLoading(false)
			setText('')
		}
	}

	return (
		<form className="message-input" onSubmit={handleSubmit}>
			<input value={text} onChange={e=>setText(e.target.value)} placeholder="Type your message..." />
			<button type="submit" disabled={loading}>{loading? 'Sending...':'Send'}</button>
		</form>
	)
}
