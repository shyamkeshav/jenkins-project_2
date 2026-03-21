pipeline {
    agent any
    
    environment {
        REGISTRY = "ghcr.io/shyamkeshav/jenkins-project_2"
        IMAGE_TAG = "${env.BUILD_NUMBER}"
        // Make sure the ID below exactly matches your Jenkins Credentials ID
        GH_CREDS = credentials('github-token')
    }

    stages {
        stage('Docker Build') {
            steps {
                echo "Building Image: ${env.REGISTRY}:${env.IMAGE_TAG}"
                sh "docker build -t ${env.REGISTRY}:${env.IMAGE_TAG} ."
            }
        }

        stage('Login & Push to GitHub') {
            steps {
                sh "echo ${GH_CREDS_PSW} | docker login ghcr.io -u ${GH_CREDS_USR} --password-stdin"
                
                echo "Pushing Image..."
                sh "docker push ${env.REGISTRY}:${env.IMAGE_TAG}"
                
                sh "docker tag ${env.REGISTRY}:${env.IMAGE_TAG} ${env.REGISTRY}:latest"
                sh "docker push ${env.REGISTRY}:latest"
            }
        }
    }

    post {
        always {
            // FIX: We wrap the cleanup in 'node' to give it a workspace context
            script {
                echo "Cleaning up local Docker images to save space..."
                sh "docker rmi ${env.REGISTRY}:${env.IMAGE_TAG} || true"
                sh "docker rmi ${env.REGISTRY}:latest || true"
                sh "docker logout ghcr.io || true"
                // This clears unused build layers (dangling images)
                sh "docker image prune -f"
            }
        }
        success {
            echo "Pipeline finished successfully."
        }
        failure {
            echo "Pipeline failed. Check credentials or Dockerfile syntax."
        }
    }
}