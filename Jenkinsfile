pipeline {
    agent any

    environment {
        AWS_REGION = 'eu-north-1'
        IMAGE_NAME = 'ybg-website'
        IMAGE_TAG = "${BUILD_NUMBER}"
        ECR_REPO = '249173798495.dkr.ecr.eu-north-1.amazonaws.com/ybg-website'

        APP_SERVER = '172.31.15.23'
        APP_USER = 'ubuntu'
        APP_DIR = '/home/ubuntu/ybg_website'
    }

    stages {

        stage('Checkout') {
            steps {
                git branch: 'main',
                    credentialsId: 'github-pat',
                    url: 'https://github.com/karthikdasaram/ybg_devops_pipeline.git'
            }
        }

        stage('Verify Tools') {
            steps {
                sh '''
                    echo "Git Version"
                    git --version

                    echo "Docker Version"
                    docker --version

                    echo "AWS CLI Version"
                    aws --version
                '''
            }
        }

        stage('Build Docker Image') {
            steps {
                sh '''
                    docker build -t ${IMAGE_NAME}:${IMAGE_TAG} .
                '''
            }
        }

        stage('Login to Amazon ECR') {
            steps {
                sh '''
                    aws ecr get-login-password --region ${AWS_REGION} | \
                    docker login \
                    --username AWS \
                    --password-stdin \
                    249173798495.dkr.ecr.eu-north-1.amazonaws.com
                '''
            }
        }

        stage('Push Image to Amazon ECR') {
            steps {
                sh '''
                    docker tag ${IMAGE_NAME}:${IMAGE_TAG} ${ECR_REPO}:${IMAGE_TAG}
                    docker tag ${IMAGE_NAME}:${IMAGE_TAG} ${ECR_REPO}:latest

                    docker push ${ECR_REPO}:${IMAGE_TAG}
                    docker push ${ECR_REPO}:latest
                '''
            }
        }

        stage('Deploy to Application EC2') {
            steps {
                sh '''
                ssh -o StrictHostKeyChecking=no ${APP_USER}@${APP_SERVER} << EOF

                set -e

                cd ${APP_DIR}

                aws ecr get-login-password --region ${AWS_REGION} | \
                docker login \
                --username AWS \
                --password-stdin \
                249173798495.dkr.ecr.eu-north-1.amazonaws.com

                docker compose pull

                docker compose up -d

                docker image prune -f

                docker ps

                exit
EOF
                '''
            }
        }
    }

    post {

        success {
            echo '========================================'
            echo ' CI/CD PIPELINE COMPLETED SUCCESSFULLY'
            echo ' Source Code Checked Out'
            echo ' Docker Image Built'
            echo ' Image Pushed to Amazon ECR'
            echo ' Application Deployed Successfully'
            echo '========================================'
        }

        failure {
            echo '========================================'
            echo ' PIPELINE FAILED'
            echo 'Check the Jenkins Console Output'
            echo '========================================'
        }
    }
}
