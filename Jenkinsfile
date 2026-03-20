pipeline {
    agent any
    
    environment {
        // GitHub Container Registry URL (ghcr.io)
        // Format: ghcr.io/YOUR_GITHUB_USER/REPO_NAME
        REGISTRY = "ghcr.io/shyamkeshav/jenkins-project_2"
        IMAGE_TAG = "${env.BUILD_NUMBER}"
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
                // Use the token to login to GitHub Packages
                sh "echo ${GH_CREDS_PSW} | docker login ghcr.io -u ${GH_CREDS_USR} --password-stdin"
                
                echo "Pushing Image..."
                sh "docker push ${env.REGISTRY}:${env.IMAGE_TAG}"
                
                // Also tag and push as 'latest'
                sh "docker tag ${env.REGISTRY}:${env.IMAGE_TAG} ${env.REGISTRY}:latest"
                sh "docker push ${env.REGISTRY}:latest"
            }
        }
    }

    // THIS IS THE PART THAT SAVES YOUR T3.MICRO DISK SPACE
    post {
        always {
            echo "Cleaning up local Docker images to save space..."
            // These commands run even if the build fails
            sh "docker rmi ${env.REGISTRY}:${env.IMAGE_TAG} || true"
            sh "docker rmi ${env.REGISTRY}:latest || true"
            
            // Logout for security
            sh "docker logout ghcr.io"
        }
        success {
            echo "Pipeline finished successfully and local image deleted."
        }
        failure {
            echo "Pipeline failed, but local image was still deleted for safety."
        }
    }
}
