pipeline {
    agent any

    options {
        disableConcurrentBuilds()
        timeout(time: 15, unit: 'MINUTES')
    }

    triggers {
        // Checks GitHub every minute and runs only when main has changed.
        pollSCM('* * * * *')
    }

    environment {
        IMAGE = "inventory-api:${env.BUILD_NUMBER}"
        CONTAINER = 'inventory-api'
    }

    stages {
        stage('Install Dependencies') {
            steps {
                sh 'npm ci'
            }
        }
        stage('Test') {
            steps {
                sh 'npm test'
            }
        }
        stage('Build Docker Image') {
            steps {
                sh 'docker build -t "$IMAGE" .'
            }
        }
        stage('Deploy') {
            steps {
                sh '''
                    docker rm -f "$CONTAINER" || true
                    docker run -d --name "$CONTAINER" --restart unless-stopped -p 3000:3000 "$IMAGE"
                    curl --fail --silent --show-error --retry 10 --retry-delay 2 --retry-all-errors http://localhost:3000/health
                '''
            }
        }
    }

    post {
        success { echo 'Deployment successful' }
        failure { echo 'Pipeline failed' }
    }
}
