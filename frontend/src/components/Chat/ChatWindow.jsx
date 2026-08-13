import React, { useEffect, useRef, useState } from 'react'
import MessageList from './MessageList'
import MessageInput from './MessageInput'
import TypingIndicator from './TypingIndicator'
import { getProfile } from '../../services/profileApi'
import './Chat.css'

const DEFAULT_PROFILE = {
  name: 'Ganesh',
  education: 'Diploma in CSE at Akshaya Polytechnic; currently pursuing B.Tech in CSE at MS Ramaiah College, Bangalore',
  location: 'Kallambella',
  college: 'MS Ramaiah College, Bangalore',
  internship: 'Salesforce internship',
  skills: ['DevOps', 'Cloud', 'Salesforce', 'Cyber Security', 'CSE', 'Python', 'NLP', 'Linux', 'CI/CD'],
  focus: ['DevOps', 'Cloud', 'NLP', 'Automation', 'Infrastructure as Code'],
  learning: 'He is learning DevOps, cloud platforms, NLP, automation, and modern deployment practices.',
  cloud_knowledge: 'Ganesh is learning cloud fundamentals like AWS, Azure, virtualization, IAM, containers, networking, and CI/CD. He understands that cloud computing helps teams deploy faster, scale reliably, and reduce infrastructure costs.',
  devops_knowledge: 'Ganesh is learning DevOps practices such as Git, CI/CD pipelines, containerization with Docker, Kubernetes basics, automated testing, monitoring, and infrastructure automation.',
  devops_detailed: {
    definition: 'DevOps is a combination of software development (Dev) and IT operations (Ops) that aims to shorten the systems development lifecycle and provide continuous delivery with high software quality.',
    core_practices: ['Continuous Integration (CI)', 'Continuous Deployment (CD)', 'Infrastructure as Code (IaC)', 'Containerization', 'Orchestration', 'Monitoring and Logging', 'Automated Testing'],
    tools: ['Git/GitHub', 'Jenkins', 'Docker', 'Kubernetes', 'Terraform', 'Ansible', 'Prometheus', 'ELK Stack', 'GitLab CI/CD']
  }
}

export default function ChatWindow() {
  const [profile, setProfile] = useState(DEFAULT_PROFILE)
  const [messages, setMessages] = useState([
    { id: 1, sender: 'assistant', text: 'Hello Ganesh! How can I help you today?' }
  ])
  const [typing, setTyping] = useState(false)
  const containerRef = useRef(null)

  useEffect(() => {
    const loadProfile = async () => {
      try {
        const saved = await getProfile()
        if (saved && Object.keys(saved).length > 0) {
          setProfile(saved)
        }
      } catch (error) {
        console.error('Profile load failed:', error)
      }
    }

    loadProfile()
  }, [])

  useEffect(() => {
    if (containerRef.current) {
      containerRef.current.scrollTop = containerRef.current.scrollHeight
    }
  }, [messages, typing])

  const getPersonalizedReply = (text) => {
    const lower = text.toLowerCase()
    const name = profile.name || DEFAULT_PROFILE.name
    const college = profile.college || DEFAULT_PROFILE.college
    const location = profile.location || 'Kallambella'
    const internship = profile.internship || DEFAULT_PROFILE.internship
    const skills = profile.skills?.length ? profile.skills.join(', ') : DEFAULT_PROFILE.skills.join(', ')
    const focus = profile.focus?.length ? profile.focus.join(', ') : DEFAULT_PROFILE.focus.join(', ')
    const learning = profile.learning || DEFAULT_PROFILE.learning
    const cloudKnowledge = profile.cloud_knowledge || DEFAULT_PROFILE.cloud_knowledge
    const devopsKnowledge = profile.devops_knowledge || DEFAULT_PROFILE.devops_knowledge

    if (lower.includes('college') || lower.includes('school') || lower.includes('ramaiah') || lower.includes('ms ramaiah')) {
      return `Your college is ${college}. You are pursuing B.Tech in CSE there in Bangalore.`
    }

    if (lower.includes('name') || lower.includes('who are you') || lower.includes('your name')) {
      return `My name is Ganesh Chatbot, and I am here to help ${name}.`
    }

    if (lower.includes('from') || lower.includes('location') || lower.includes('kallambella') || lower.includes('bangalore')) {
      return `${name} is from ${location}. He is studying in Bangalore at ${college}.`
    }

    if (lower.includes('study') || lower.includes('education') || lower.includes('cse') || lower.includes('cyber')) {
      return `You completed Diploma in CSE at Akshaya Polytechnic, and now you are studying B.Tech in CSE at ${college}.`
    }

    if (lower.includes('skill') || lower.includes('technology') || lower.includes('salesforce')) {
      return `${name} is skilled in ${skills}. His main focus areas are ${focus}, and he is currently doing a ${internship}.`
    }

    if (lower.includes('internship')) {
      return `${name} is doing a ${internship} internship.`
    }

    if (lower.includes('explain devops') || lower.includes('devops definition') || lower.includes('what is devops')) {
      return `DevOps is a combination of software development and IT operations that aims to shorten development lifecycles and provide continuous delivery. ${name} is learning DevOps practices including CI/CD pipelines, containerization with Docker, Kubernetes orchestration, Infrastructure as Code with Terraform, automated testing, and monitoring using Prometheus & Grafana.`
    }

    if (lower.includes('devops tools') || lower.includes('devops technologies')) {
      return `${name} is learning essential DevOps tools: Git/GitHub for version control, Jenkins & GitLab CI/CD for automation, Docker for containerization, Kubernetes for orchestration, Terraform for Infrastructure as Code, Ansible for configuration management, and Prometheus/ELK for monitoring and logging.`
    }

    if (lower.includes('docker')) {
      return `Docker is a containerization platform that packages applications with all dependencies into containers that run consistently anywhere. ${name} is learning Docker basics: creating images, running containers, using Docker Compose for multi-container apps, and pushing images to registries.`
    }

    if (lower.includes('kubernetes') || lower.includes('k8s')) {
      return `Kubernetes (K8s) is an orchestration platform for managing containerized applications at scale. ${name} is learning K8s concepts: pods (smallest deployable unit), deployments, services (exposing apps), namespaces (logical isolation), and how K8s handles auto-scaling and load balancing.`
    }

    if (lower.includes('ci/cd') || lower.includes('pipeline')) {
      return `CI/CD stands for Continuous Integration and Continuous Deployment. ${name} is learning to build pipelines where code commits trigger automated testing, build Docker images, run security scans, and deploy to production automatically. This enables faster releases and better code quality.`
    }

    if (lower.includes('infrastructure as code') || lower.includes('iac')) {
      return `Infrastructure as Code (IaC) means managing IT infrastructure through code. ${name} is learning tools like Terraform to provision cloud resources (VMs, networks, databases) programmatically, making infrastructure versioned, repeatable, and scalable.`
    }

    if (lower.includes('monitoring') || lower.includes('observability')) {
      return `${name} understands that monitoring is critical in DevOps. He is learning Prometheus for metrics collection, Grafana for visualization, ELK Stack (Elasticsearch, Logstash, Kibana) for log aggregation, to track application performance, errors, and system health in real-time.`
    }

    if (lower.includes('devops')) {
      return `${devopsKnowledge} His learning includes: CI/CD pipelines with Jenkins, containerization with Docker, orchestration with Kubernetes, Infrastructure as Code with Terraform, monitoring with Prometheus & Grafana, and automation workflows. He is building expertise in modern deployment and infrastructure practices.`
    }

    if (lower.includes('cloud')) {
      return `${cloudKnowledge} He is learning AWS/Azure basics, IAM, containers, networking, and deployment automation. ${name} understands how cloud enables teams to deploy faster, scale reliably, and reduce infrastructure costs.`
    }

    if (lower.includes('nlp')) {
      return `NLP stands for Natural Language Processing. Ganesh is learning how text and language are processed using AI, including sentiment analysis, chatbots, and language understanding.`
    }

    if (lower.includes('learn') || lower.includes('what are you learning') || lower.includes('study')) {
      return `${learning} He is especially interested in ${focus}. His primary focus is on DevOps practices, cloud infrastructure, and automation technologies.`
    }

    return `I know that ${name} is from ${location}, studied CSE at Akshaya Polytechnic, and is now pursuing B.Tech in CSE at ${college}. His skills include ${skills}. He is learning ${focus}, especially around DevOps and cloud infrastructure. Feel free to ask me about DevOps, Cloud, Docker, Kubernetes, CI/CD, or any of his other interests!`
  }

  const handleSend = (text) => {
    const userMessage = { id: Date.now(), sender: 'user', text }
    setMessages((current) => [...current, userMessage])
    setTyping(true)

    window.setTimeout(() => {
      setMessages((current) => [
        ...current,
        { id: Date.now() + 1, sender: 'assistant', text: getPersonalizedReply(text) }
      ])
      setTyping(false)
    }, 600)
  }

  return (
    <div className="chat-container">
      <div className="chat-main">
        <MessageList messages={messages} refProp={containerRef} />
        {typing && <TypingIndicator />}
        <MessageInput onSend={handleSend} />
      </div>
    </div>
  )
}
