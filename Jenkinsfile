pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
                checkout scm
                echo 'CareerFlow source code retrieved successfully'
            }
        }

        stage('Verify Repository') {
            steps {
                sh '''
                    echo "Checking CareerFlow project files..."
                    git --version
                    test -f frontend/package.json
                    test -f backend/package.json
                    test -f docker-compose.yml
                    echo "CareerFlow repository verified!"
                '''
            }
        }
    }

    post {
        success {
            echo 'CareerFlow CI initial verification PASSED!'
        }

        failure {
            echo 'CareerFlow CI initial verification FAILED!'
        }
    }
}
