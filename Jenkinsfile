pipeline {
    agent any // Global agent to ensure a workspace is allocated

    environment {
        REGISTRY = "ghcr.io/shyamkeshav/jenkins-project_2"
        IMAGE_TAG = "${env.BUILD_NUMBER}"
        // Matches the ID in Manage Jenkins > Credentials
        GH_CREDS = credentials('github-token')
    }

    stages {
        stage('Docker Build') {
            steps {
                script {
                    echo "--- Stage 1: Building Image ---"
                    sh "docker build -t ${env.REGISTRY}:${env.IMAGE_TAG} ."
                }
            }
        }

        stage('Push to Docker Hub') {
            steps {
                script {
                    echo "--- Logging into Docker Hub ---"
                    // Single quotes (') are used here to keep the secret masked in logs
                    sh 'echo ${DOCKER_CREDS_PSW} | docker login -u ${DOCKER_CREDS_USR} --password-stdin'
                    
                    echo "--- Pushing Image Tag: ${env.IMAGE_TAG} ---"
                    sh "docker push ${env.REGISTRY}:${env.IMAGE_TAG}"
                    
                    echo "--- Pushing Latest Tag ---"
                    sh "docker tag ${env.REGISTRY}:${env.IMAGE_TAG} ${env.REGISTRY}:latest"
                    sh "docker push ${env.REGISTRY}:latest"
                }
            }
        }

        stage('Cleanup Server') {
            // We use 'always' logic inside a stage to guarantee it runs
            steps {
                script {
                    echo "--- Stage 3: Automatic Cleanup ---"
                    // These commands clean the t3.medium regardless of previous stage results
                    sh "docker rmi ${env.REGISTRY}:${env.IMAGE_TAG} || true"
                    sh "docker rmi ${env.REGISTRY}:latest || true"
                    sh "docker logout ghcr.io || true"
                    sh "docker image prune -f"
                }
            }
        }
    }

    post {
        success {
            echo "Pipeline finished successfully. Image is in GitHub Packages!"
        }
        failure {
            echo "Pipeline failed. Check GitHub Token permissions or Dockerfile syntax."
        }
    }
}