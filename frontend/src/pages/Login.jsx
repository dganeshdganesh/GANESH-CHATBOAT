import React from 'react'

export default function Login() {
  return (
    <div style={{ padding: 24 }}>
      <h2>Login</h2>
      <p>Demo login screen for the AI chatbot.</p>
      <button onClick={() => (window.location.hash = '#/chat')}>Continue</button>
    </div>
  )
}
