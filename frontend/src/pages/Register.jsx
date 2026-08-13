import React from 'react'

export default function Register() {
  return (
    <div style={{ padding: 24 }}>
      <h2>Register</h2>
      <p>Create your AI chatbot account.</p>
      <button onClick={() => (window.location.hash = '#/chat')}>Create account</button>
    </div>
  )
}
