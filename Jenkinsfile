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
            script {
                // Wrap in a catchError so cleanup issues dont fail the build
                catchError(buildResult: 'SUCCESS', stageResult: 'FAILURE') {
                    echo "Cleaning up local Docker environment..."
                    sh "docker rmi ${env.REGISTRY}:${env.IMAGE_TAG} || true"
                    sh "docker rmi ${env.REGISTRY}:latest || true"
                    sh "docker logout ghcr.io || true"
                    // prune -f is the industry standard for keeping the t3.mediums healthy
                    sh "docker image prune -f"
                }
            }
        }
    
        success {
            echo "Pipeline finished successfully. Jolly"
        }
        failure {
            echo "Pipeline failed. Check credentials or Dockerfile syntax."
        }
    }
}
