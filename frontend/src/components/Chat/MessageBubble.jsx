import React from 'react'

export default function MessageBubble({ message }) {
  return (
    <div className={`msg ${message.sender}`}>
      {message.text}
    </div>
  )
}
