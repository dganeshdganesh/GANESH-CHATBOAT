pipeline {
    agent any

    options {
        buildDiscarder(logRotator(numToKeepStr: '10'))
        disableConcurrentBuilds()
        timeout(time: 1, unit: 'HOURS')
    }

    environment {
        REGISTRY = credentials('docker-registry-url')
        REGISTRY_CREDENTIALS = credentials('docker-registry-credentials')
        GITHUB_CREDENTIALS = credentials('github-credentials')
        KUBECONFIG = credentials('kubeconfig')
        APP_NAME = 'chatbot'
        DOCKER_BUILDKIT = '1'
    }

    stages {
        stage('Checkout') {
            steps {
                echo '🔄 Checking out code...'
                checkout scm
                script {
                    env.GIT_COMMIT_MSG = sh(
                        script: "git log -1 --pretty=%B",
                        returnStdout: true
                    ).trim()
                    env.BUILD_VERSION = sh(
                        script: "echo ${BUILD_NUMBER}",
                        returnStdout: true
                    ).trim()
                }
            }
        }

        stage('Build Backend') {
            steps {
                echo '🐍 Building backend...'
                script {
                    sh '''
                        docker build \
                            -f docker/Dockerfile.backend.prod \
                            -t ${REGISTRY}/${APP_NAME}-backend:${BUILD_VERSION} \
                            -t ${REGISTRY}/${APP_NAME}-backend:latest \
                            .
                    '''
                }
            }
        }

        stage('Build Frontend') {
            steps {
                echo '⚛️  Building frontend...'
                script {
                    sh '''
                        docker build \
                            -f docker/Dockerfile.frontend.prod \
                            -t ${REGISTRY}/${APP_NAME}-frontend:${BUILD_VERSION} \
                            -t ${REGISTRY}/${APP_NAME}-frontend:latest \
                            .
                    '''
                }
            }
        }

        stage('Test Backend') {
            steps {
                echo '🧪 Testing backend...'
                script {
                    sh '''
                        docker run --rm \
                            ${REGISTRY}/${APP_NAME}-backend:${BUILD_VERSION} \
                            pytest tests/ --cov=backend --cov-report=xml --cov-report=html
                    '''
                }
            }
        }

        stage('Security Scan') {
            parallel {
                stage('Scan Backend Image') {
                    steps {
                        echo '🔒 Scanning backend image...'
                        script {
                            sh '''
                                docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
                                    aquasec/trivy image \
                                    ${REGISTRY}/${APP_NAME}-backend:${BUILD_VERSION} \
                                    --exit-code 0 --severity HIGH,CRITICAL
                            '''
                        }
                    }
                }
                stage('Scan Frontend Image') {
                    steps {
                        echo '🔒 Scanning frontend image...'
                        script {
                            sh '''
                                docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
                                    aquasec/trivy image \
                                    ${REGISTRY}/${APP_NAME}-frontend:${BUILD_VERSION} \
                                    --exit-code 0 --severity HIGH,CRITICAL
                            '''
                        }
                    }
                }
            }
        }

        stage('Push Images') {
            steps {
                echo '📤 Pushing images to registry...'
                script {
                    sh '''
                        echo ${REGISTRY_CREDENTIALS_PSW} | docker login -u ${REGISTRY_CREDENTIALS_USR} --password-stdin ${REGISTRY}
                        
                        docker push ${REGISTRY}/${APP_NAME}-backend:${BUILD_VERSION}
                        docker push ${REGISTRY}/${APP_NAME}-backend:latest
                        
                        docker push ${REGISTRY}/${APP_NAME}-frontend:${BUILD_VERSION}
                        docker push ${REGISTRY}/${APP_NAME}-frontend:latest
                        
                        docker logout ${REGISTRY}
                    '''
                }
            }
        }

        stage('Deploy to Kubernetes') {
            steps {
                echo '☸️  Deploying to Kubernetes...'
                script {
                    sh '''
                        kubectl set image deployment/backend \
                            backend=${REGISTRY}/${APP_NAME}-backend:${BUILD_VERSION} \
                            -n chatbot --record
                        
                        kubectl set image deployment/frontend \
                            frontend=${REGISTRY}/${APP_NAME}-frontend:${BUILD_VERSION} \
                            -n chatbot --record
                        
                        kubectl rollout status deployment/backend -n chatbot --timeout=5m
                        kubectl rollout status deployment/frontend -n chatbot --timeout=5m
                    '''
                }
            }
        }

        stage('Health Check') {
            steps {
                echo '❤️  Performing health checks...'
                script {
                    sh '''
                        # Wait for services to be ready
                        sleep 30
                        
                        # Check backend health
                        kubectl run -it --rm debug --image=curlimages/curl --restart=Never -- \
                            curl -f http://backend.chatbot.svc.cluster.local:8000/health || exit 1
                        
                        # Check frontend
                        kubectl run -it --rm debug --image=curlimages/curl --restart=Never -- \
                            curl -f http://frontend.chatbot.svc.cluster.local:3000/ || exit 1
                    '''
                }
            }
        }
    }

    post {
        always {
            echo '🧹 Cleaning up...'
            sh 'docker system prune -f'
        }
        success {
            echo '✅ Deployment successful!'
            // Add notifications here (Slack, email, etc.)
        }
        failure {
            echo '❌ Deployment failed!'
            script {
                sh '''
                    kubectl rollout undo deployment/backend -n chatbot
                    kubectl rollout undo deployment/frontend -n chatbot
                '''
            }
        }
    }
}
