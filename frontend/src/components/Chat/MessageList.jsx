import React from 'react'
import MessageBubble from './MessageBubble'

export default function MessageList({ messages, refProp }) {
  return (
    <div className="messages" ref={refProp}>
      {messages.map((message) => (
        <MessageBubble key={message.id} message={message} />
      ))}
    </div>
  )
}
