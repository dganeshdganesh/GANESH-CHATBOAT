import React, { useState, useEffect } from 'react'
import { AuthProvider } from './context/AuthContext'
import { ChatProvider } from './context/ChatContext'
import Home from './pages/Home'
import Chat from './pages/Chat'
import About from './pages/About'
import Login from './pages/Login'
import Register from './pages/Register'

export default function App() {
  const [route, setRoute] = useState(window.location.hash || '#/')

  useEffect(() => {
    const onHash = () => setRoute(window.location.hash || '#/')
    window.addEventListener('hashchange', onHash)
    return () => window.removeEventListener('hashchange', onHash)
  }, [])

  const page =
    route === '#/chat' ? <Chat /> :
    route === '#/about' ? <About /> :
    route === '#/login' ? <Login /> :
    route === '#/register' ? <Register /> :
    <Home />

  return (
    <AuthProvider>
      <ChatProvider>
        {page}
      </ChatProvider>
    </AuthProvider>
  )
}
