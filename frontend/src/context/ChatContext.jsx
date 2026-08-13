import { createContext, useContext, useMemo, useState } from 'react'

const ChatContext = createContext(null)

export function ChatProvider({ children }) {
  const [messages, setMessages] = useState([
    {
      id: 'welcome',
      sender: 'assistant',
      text: 'Hello! I am your AI assistant. Ask me anything or try a quick prompt.'
    }
  ])

  const addUserMessage = (text) => {
    setMessages((current) => [
      ...current,
      { id: crypto.randomUUID ? crypto.randomUUID() : Date.now(), sender: 'user', text }
    ])
  }

  const addAssistantMessage = (text) => {
    setMessages((current) => [
      ...current,
      { id: crypto.randomUUID ? crypto.randomUUID() : Date.now() + 1, sender: 'assistant', text }
    ])
  }

  const clearChat = () => setMessages([{ id: 'welcome', sender: 'assistant', text: 'New conversation started.' }])

  const value = useMemo(
    () => ({ messages, setMessages, addUserMessage, addAssistantMessage, clearChat }),
    [messages]
  )

  return <ChatContext.Provider value={value}>{children}</ChatContext.Provider>
}

export function useChat() {
  const context = useContext(ChatContext)

  if (!context) {
    throw new Error('useChat must be used inside ChatProvider')
  }

  return context
}
