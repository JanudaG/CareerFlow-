pipeline {
    agent {
        label 'rootless-user-agent'
    }

    triggers {
        pollSCM('* * * * *')
    }

    tools {
        nodejs 'NodeJS-22'
    }

    environment {
        DOCKER_HOST = 'unix:///run/user/1001/docker.sock'
        FRONTEND_IMAGE = 'careerflow-frontend:ci'
        BACKEND_IMAGE = 'careerflow-backend:ci'
    }

    options {
        timestamps()
        disableConcurrentBuilds()
        skipDefaultCheckout()
    }

    stages {
        stage('Checkout GitHub') {
            steps {
                checkout scm
            }
        }

	stage('Check Project Files') {
            steps {
                sh '''
                    test -f frontend/package.json
                    test -f backend/package.json
                    test -f frontend/Dockerfile
                    test -f frontend/Dockerfile.prod
                    test -f frontend/nginx.conf
                    test -f backend/Dockerfile
                    test -f docker-compose.yml
                    test -f docker-compose.prod.yml
                    echo "Project files verified!"
                '''
            }
        }

        stage('Verify Node.js') {
            steps {
                sh '''
                    node --version
                    npm --version
                '''
            }
        }

        stage('Check Docker') {
            steps {
                sh '''
                    docker --version
                    docker compose version
                    docker ps
                '''
            }
        }

        stage('Install Backend Dependencies') {
            steps {
                dir('backend') {
                    sh 'npm ci'
                }
            }
        }

        stage('Backend Syntax Check') {
            steps {
                sh '''
                    find backend -name "*.js" \
                    -not -path "*/node_modules/*" \
                    -print0 | xargs -0 -r -n1 node --check
                '''
            }
        }

        stage('Backend Security Audit') {
            steps {
                dir('backend') {
                    sh 'npm audit --audit-level=high'
                }
            }
        }

        stage('Install Frontend Dependencies') {
            steps {
                dir('frontend') {
                    sh 'npm ci'
                }
            }
        }
stage('Frontend Security Audit') {
    steps {
        dir('frontend') {
            sh 'npm audit --audit-level=high'
        }
    }
}

        stage('Frontend Lint') {
            steps {
                dir('frontend') {
                    sh 'npm run lint'
                }
            }
        }

        stage('Frontend Production Build') {
            steps {
                dir('frontend') {
                    sh 'npm run build'
                }
            }
        }

        stage('Verify Build Output') {
            steps {
                sh '''
                    test -f frontend/dist/index.html
                    echo "Frontend build verified!"
                '''
            }
        }

        stage('Build Frontend Docker Image') {
            steps {
		sh 'docker build -f frontend/Dockerfile.prod -t "$FRONTEND_IMAGE" frontend'
            }
        }

        stage('Build Backend Docker Image') {
            steps {
                sh 'docker build -t "$BACKEND_IMAGE" backend'
            }
        }

        stage('Verify Docker Images') {
            steps {
                sh '''
                    docker image inspect "$FRONTEND_IMAGE" > /dev/null
                    docker image inspect "$BACKEND_IMAGE" > /dev/null
                    docker images
                '''
            }
        }
        stage('Push Docker Images to Docker Hub') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'dockerhub-credentials',
                    usernameVariable: 'DOCKERHUB_USERNAME',
                    passwordVariable: 'DOCKERHUB_TOKEN'
                )]) {
                    sh '''
                        set +x

                        export DOCKER_CONFIG="$(mktemp -d)"
                        trap 'rm -rf "$DOCKER_CONFIG"' EXIT

                        printf '%s' "$DOCKERHUB_TOKEN" | docker login -u "$DOCKERHUB_USERNAME" --password-stdin

                        docker tag "$FRONTEND_IMAGE" "$DOCKERHUB_USERNAME/careerflow-frontend:latest"
                        docker tag "$BACKEND_IMAGE" "$DOCKERHUB_USERNAME/careerflow-backend:latest"

                        docker push "$DOCKERHUB_USERNAME/careerflow-frontend:latest"
                        docker push "$DOCKERHUB_USERNAME/careerflow-backend:latest"

                        echo "Docker images pushed successfully!"
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'CareerFlow CI Build PASSED!'
            echo 'Triggering CareerFlow CD Pipeline...'

            build job: 'CareerFlow-CD',
                parameters: [
                    string(name: 'AZURE_VM_IP', value: '20.17.107.45'),
                    string(name: 'AZURE_VM_USER', value: 'azureuser')
                ],
                wait: false
        }

        failure {
            echo 'CareerFlow CI Build FAILED!'
        }
    }
}
