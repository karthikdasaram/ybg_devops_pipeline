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

        stage('Checkout Source Code') {
            steps {
                git branch: 'main',
                    credentialsId: 'github-pat',
                    url: 'https://github.com/karthikdasaram/ybg_devops_pipeline.git'
            }
        }

        stage('Verify Tools') {
            steps {
                sh '''
                    echo "========== VERIFYING TOOLS =========="

                    echo "Git:"
                    git --version

                    echo ""
                    echo "Docker:"
                    docker --version

                    echo ""
                    echo "AWS CLI:"
                    aws --version

                    echo "====================================="
                '''
            }
        }

        stage('Build Docker Image') {
            steps {
                sh '''
                    echo "Building Docker Image..."

                    docker build \
                    -t ${IMAGE_NAME}:${IMAGE_TAG} .

                    echo "Docker Image Built Successfully"
                '''
            }
        }

        stage('Login to Amazon ECR') {
            steps {
                sh '''
                    echo "Logging into Amazon ECR..."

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
                    echo "Tagging Docker Image..."

                    docker tag ${IMAGE_NAME}:${IMAGE_TAG} ${ECR_REPO}:${IMAGE_TAG}
                    docker tag ${IMAGE_NAME}:${IMAGE_TAG} ${ECR_REPO}:latest

                    echo "Pushing Build Image..."
                    docker push ${ECR_REPO}:${IMAGE_TAG}

                    echo "Updating Latest Image..."
                    docker push ${ECR_REPO}:latest

                    echo "Docker Image Successfully Pushed"
                '''
            }
        }

        stage('Deploy to Application EC2') {
            steps {
                sh """
ssh -o StrictHostKeyChecking=no ${APP_USER}@${APP_SERVER} <<EOF
set -e

echo "========== DEPLOYMENT STARTED =========="

cd ${APP_DIR}

echo "Logging into Amazon ECR..."

aws ecr get-login-password --region ${AWS_REGION} | \
docker login \
--username AWS \
--password-stdin \
249173798495.dkr.ecr.eu-north-1.amazonaws.com

echo ""
echo "Pulling Latest Docker Image..."
docker-compose pull

echo ""
echo "Stopping Existing Containers..."
docker-compose down

echo ""
echo "Starting New Containers..."
docker-compose up -d

echo ""
echo "Cleaning Unused Docker Images..."
docker image prune -f

echo ""
echo "Running Containers:"
docker ps

echo ""
echo "========== DEPLOYMENT SUCCESSFUL =========="

EOF
"""
            }
        }
    }

    post {

        success {
            echo ''
            echo '========================================='
            echo ' CI/CD PIPELINE COMPLETED SUCCESSFULLY'
            echo '========================================='
            echo 'Source Code Checked Out'
            echo 'Docker Image Built'
            echo 'Image Pushed to Amazon ECR'
            echo 'Application Deployed Successfully'
            echo '========================================='
        }

        failure {
            echo ''
            echo '========================================='
            echo ' CI/CD PIPELINE FAILED'
            echo '========================================='
            echo 'Check Jenkins Console Output'
            echo '========================================='
        }

        always {
            cleanWs()
        }
    }
}
