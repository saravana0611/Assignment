pipeline {
    agent any
    
    environment {
        DOCKER_IMAGE = 'devops-sample-app'
        DOCKER_TAG = "${env.BUILD_NUMBER}"
        REGISTRY = 'localhost:5000'
    }
    
    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }
        
        stage('Install Dependencies') {
            steps {
                dir('app') {
                    sh 'npm ci'
                }
            }
        }
        
        stage('Test') {
            steps {
                dir('app') {
                    sh 'npm test'
                }
            }
            post {
                always {
                    publishTestResults testResultsPattern: 'app/coverage/**/*.xml'
                    publishCoverage adapters: [coberturaAdapter('app/coverage/cobertura-coverage.xml')]
                }
            }
        }
        
        stage('Build Docker Image') {
            steps {
                dir('app') {
                    sh """
                        docker build -t ${DOCKER_IMAGE}:${DOCKER_TAG} .
                        docker tag ${DOCKER_IMAGE}:${DOCKER_TAG} ${DOCKER_IMAGE}:latest
                    """
                }
            }
        }
        
        stage('Run Container') {
            steps {
                sh """
                    docker stop ${DOCKER_IMAGE} || true
                    docker rm ${DOCKER_IMAGE} || true
                    docker run -d --name ${DOCKER_IMAGE} -p 3000:3000 ${DOCKER_IMAGE}:${DOCKER_TAG}
                """
            }
        }
        
        stage('Health Check') {
            steps {
                sh 'sleep 5'
                sh 'curl -f http://localhost:3000/health || exit 1'
            }
        }
    }
    
    post {
        success {
            echo 'Pipeline succeeded!'
            // Uncomment for email notification
            // emailext (
            //     subject: "Build Success: ${env.JOB_NAME} - ${env.BUILD_NUMBER}",
            //     body: "Build succeeded. Check console output: ${env.BUILD_URL}",
            //     to: "devops@example.com"
            // )
        }
        failure {
            echo 'Pipeline failed!'
            // Uncomment for email notification
            // emailext (
            //     subject: "Build Failed: ${env.JOB_NAME} - ${env.BUILD_NUMBER}",
            //     body: "Build failed. Check console output: ${env.BUILD_URL}",
            //     to: "devops@example.com"
            // )
        }
        always {
            cleanWs()
        }
    }
}

