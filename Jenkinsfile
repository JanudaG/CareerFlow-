pipeline {
    agent any

    triggers {
        pollSCM('* * * * *')
}
    tools {
        nodejs 'NodeJS-22'
    }

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    stages {
        stage('Checkout GitHub') {
            steps {
                checkout scm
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

        stage('Install Frontend Dependencies') {
            steps {
                dir('frontend') {
                    sh 'npm ci'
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
    }

    post {
        success {
            echo 'CareerFlow CI Build PASSED!'
        }

        failure {
            echo 'CareerFlow CI Build FAILED!'
        }
    }
}
