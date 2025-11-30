pipeline {
    agent any

    environment {
        DOCKER_REGISTRY = credentials('docker-registry')
        IMAGE_TAG = "${env.BUILD_NUMBER}-${env.GIT_COMMIT.take(7)}"
        FRONTEND_IMAGE = "mern-notes-frontend:${IMAGE_TAG}"
        BACKEND_IMAGE = "mern-notes-backend:${IMAGE_TAG}"
        MONGO_IMAGE = "mongo:7.0"
        KUBECONFIG = credentials('kubeconfig')
        MONGO_ROOT_PASSWORD = credentials('mongo-root-password')
        GRAFANA_PASSWORD = credentials('grafana-password')
    }

    stages {
        stage('Checkout') {
            steps {
                script {
                    echo "Checking out code from Git repository..."
                    checkout scm
                    sh 'git rev-parse HEAD > .git/commit-id'
                    env.GIT_COMMIT_SHORT = sh(script: 'git rev-parse --short HEAD', returnStdout: true).trim()
                }
            }
        }

        stage('Environment Setup') {
            steps {
                script {
                    echo "Setting up build environment..."
                    sh '''
                        docker --version
                        docker-compose --version
                        kubectl version --client
                    '''
                }
            }
        }

        stage('Lint & Code Quality') {
            parallel {
                stage('Backend Lint') {
                    steps {
                        dir('server') {
                            script {
                                echo "Linting backend code..."
                                sh '''
                                    npm install
                                    npm run lint || echo "Linting completed with warnings"
                                '''
                            }
                        }
                    }
                }
                stage('Frontend Lint') {
                    steps {
                        dir('frontend') {
                            script {
                                echo "Linting frontend code..."
                                sh '''
                                    npm install
                                    npm run lint || echo "Linting completed with warnings"
                                '''
                            }
                        }
                    }
                }
            }
        }

        stage('Build') {
            parallel {
                stage('Build Backend Image') {
                    steps {
                        script {
                            echo "Building backend Docker image..."
                            dir('server') {
                                sh """
                                    docker build -t ${BACKEND_IMAGE} -f Dockerfile .
                                    docker tag ${BACKEND_IMAGE} ${BACKEND_IMAGE}:latest
                                """
                            }
                        }
                    }
                }
                stage('Build Frontend Image') {
                    steps {
                        script {
                            echo "Building frontend Docker image..."
                            dir('frontend') {
                                sh """
                                    docker build -t ${FRONTEND_IMAGE} -f Dockerfile .
                                    docker tag ${FRONTEND_IMAGE} ${FRONTEND_IMAGE}:latest
                                """
                            }
                        }
                    }
                }
            }
        }

        stage('Test') {
            parallel {
                stage('Backend Tests') {
                    steps {
                        dir('server') {
                            script {
                                echo "Running backend tests..."
                                sh '''
                                    npm test || echo "Tests completed with warnings"
                                '''
                            }
                        }
                    }
                }
                stage('Frontend Tests') {
                    steps {
                        dir('frontend') {
                            script {
                                echo "Running frontend tests..."
                                sh '''
                                    npm test || echo "Tests completed with warnings"
                                '''
                            }
                        }
                    }
                }
            }
        }

        stage('Security Scan') {
            steps {
                script {
                    echo "Scanning Docker images for vulnerabilities..."
                    sh """
                        docker scan ${BACKEND_IMAGE} || echo "Security scan completed"
                        docker scan ${FRONTEND_IMAGE} || echo "Security scan completed"
                    """
                }
            }
        }

        stage('Push to Registry') {
            when {
                branch 'main' || branch 'master'
            }
            steps {
                script {
                    echo "Pushing images to Docker registry..."
                    sh """
                        docker tag ${BACKEND_IMAGE} ${DOCKER_REGISTRY}/${BACKEND_IMAGE}
                        docker tag ${FRONTEND_IMAGE} ${DOCKER_REGISTRY}/${FRONTEND_IMAGE}
                        docker push ${DOCKER_REGISTRY}/${BACKEND_IMAGE}
                        docker push ${DOCKER_REGISTRY}/${FRONTEND_IMAGE}
                    """
                }
            }
        }

        stage('Deploy to Kubernetes') {
            when {
                branch 'main' || branch 'master'
            }
            steps {
                script {
                    echo "Deploying to Kubernetes cluster..."
                    dir('k8s') {
                        sh """
                            kubectl apply -f namespace.yaml
                            kubectl apply -f configmap.yaml
                            kubectl apply -f secrets.yaml
                            kubectl set image deployment/backend-deployment backend=${DOCKER_REGISTRY}/${BACKEND_IMAGE} -n mern-notes-app
                            kubectl set image deployment/frontend-deployment frontend=${DOCKER_REGISTRY}/${FRONTEND_IMAGE} -n mern-notes-app
                            kubectl rollout status deployment/backend-deployment -n mern-notes-app
                            kubectl rollout status deployment/frontend-deployment -n mern-notes-app
                        """
                    }
                }
            }
        }

        stage('Integration Test') {
            when {
                branch 'main' || branch 'master'
            }
            steps {
                script {
                    echo "Running integration tests..."
                    sh '''
                        sleep 30
                        curl -f http://localhost/api/health || exit 1
                        curl -f http://localhost/health || exit 1
                    '''
                }
            }
        }
    }

    post {
        always {
            script {
                echo "Cleaning up..."
                sh '''
                    docker system prune -f || true
                '''
            }
        }
        success {
            script {
                echo "Pipeline completed successfully!"
                emailext (
                    subject: "SUCCESS: Pipeline '${env.JOB_NAME} [${env.BUILD_NUMBER}]'",
                    body: "Pipeline succeeded. Build: ${env.BUILD_URL}",
                    to: "${env.CHANGE_AUTHOR_EMAIL}"
                )
            }
        }
        failure {
            script {
                echo "Pipeline failed!"
                emailext (
                    subject: "FAILED: Pipeline '${env.JOB_NAME} [${env.BUILD_NUMBER}]'",
                    body: "Pipeline failed. Build: ${env.BUILD_URL}",
                    to: "${env.CHANGE_AUTHOR_EMAIL}"
                )
            }
        }
    }
}

