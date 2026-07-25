pipeline {
    agent any

    // Bypass local webhook networking issues: poll the repo every 2 minutes.
    triggers {
        pollSCM('H/2 * * * *')
    }

    environment {
        IMAGE_NAME = "my-pipeline-app:latest"
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build Docker Image') {
            steps {
                sh 'docker build -t ${IMAGE_NAME} .'
            }
        }

        stage('Terraform Init') {
            steps {
                dir('terraform') {
                    sh 'terraform init -input=false'
                }
            }
        }

        stage('Terraform Apply') {
            steps {
                dir('terraform') {
                    sh 'terraform apply -auto-approve -input=false'
                }
            }
        }
    }

    post {
        success {
            echo 'Pipeline complete. App deployed via Terraform + Docker.'
        }
        failure {
            echo 'Pipeline failed. Check the stage logs above.'
        }
    }
}
