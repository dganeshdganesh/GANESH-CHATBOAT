import React, { useEffect, useState } from 'react'
import './Welcome.css'

const suggestions = [
  "Summarize this week's work",
  "Draft a product launch email",
  "Explain this codebase to me"
]

const Crackers = () => {
  const [crackers, setCrackers] = useState([])

  useEffect(() => {
    const generateCrackers = () => {
      const newCrackers = Array.from({ length: 50 }).map((_, i) => ({
        id: i,
        left: Math.random() * 100,
        delay: Math.random() * 2,
        duration: 2.5 + Math.random() * 1.5
      }))
      setCrackers(newCrackers)
    }
    generateCrackers()
  }, [])

  return (
    <div className="crackers-container">
      {crackers.map(cracker => (
        <div
          key={cracker.id}
          className="cracker"
          style={{
            left: `${cracker.left}%`,
            '--delay': `${cracker.delay}s`,
            '--duration': `${cracker.duration}s`
          }}
        />
      ))}
    </div>
  )
}

export default function WelcomeScreen() {
  return (
    <div className="welcome-screen">
      <Crackers />
      <div className="welcome-card">
        <p className="eyebrow">Welcome</p>
        <h1>GANESH CHATBOT</h1>
        <div className="search-row">
          <input type="text" placeholder="Ask anything..." />
          <button type="button" onClick={() => (window.location.hash = '#/chat')}>Ask</button>
        </div>

        <div className="prompt-grid">
          {suggestions.map((text) => (
            <button key={text} type="button" className="prompt-card" onClick={() => (window.location.hash = '#/chat')}>
              {text}
            </button>
          ))}
        </div>
      </div>
    </div>
  )
}
