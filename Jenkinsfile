pipeline {
    agent any
    options { timestamps(); disableConcurrentBuilds(); skipDefaultCheckout(true) }
    parameters {
        string(name: 'AWS_REGION', defaultValue: 'ap-south-1')
        string(name: 'ECR_REPOSITORY', defaultValue: 'java-application')
        string(name: 'EKS_CLUSTER', defaultValue: 'devops-release-cluster')
    }
    environment {
        KUBECONFIG = "${WORKSPACE}/.kubeconfig"
        DOCKER_CONFIG = "${WORKSPACE}/.docker-config"
    }
    stages {
        stage('Checkout') { steps { checkout scm } }
        stage('Build and Test') {
            steps { sh 'mvn -B clean verify' }
            post { always { junit allowEmptyResults: true, testResults: 'target/surefire-reports/*.xml' } }
        }
        stage('Docker Build and Tag') {
            steps {
                script {
                    env.AWS_ACCOUNT = sh(script: 'aws sts get-caller-identity --query Account --output text', returnStdout: true).trim()
                    env.REGISTRY = "${env.AWS_ACCOUNT}.dkr.ecr.${params.AWS_REGION}.amazonaws.com"
                    env.IMAGE = "${env.REGISTRY}/${params.ECR_REPOSITORY}:${env.BUILD_NUMBER}-${env.GIT_COMMIT.take(8)}"
                }
                sh 'docker build -t "$IMAGE" .'
            }
        }
        stage('Image Scan') { steps { sh 'trivy image --exit-code 1 --severity HIGH,CRITICAL "$IMAGE"' } }
        stage('ECR Login and Push') {
            steps {
                sh 'aws ecr get-login-password --region "$AWS_REGION" | docker login --username AWS --password-stdin "$REGISTRY"'
                sh 'docker push "$IMAGE"'
            }
        }
        stage('Deploy to EKS') {
            steps {
                sh '''
                    set -eu
                    aws eks update-kubeconfig --region "$AWS_REGION" --name "$EKS_CLUSTER"
                    kubectl apply -f kubernetes/namespace.yaml
                    kubectl apply -f kubernetes/service.yaml
                    if kubectl -n java-application get deployment java-application >/dev/null 2>&1; then
                        touch .previous-deployment
                    else
                        rm -f .previous-deployment
                    fi
                    sed "s|IMAGE_PLACEHOLDER|$IMAGE|g" kubernetes/deployment.yaml | kubectl apply -f -
                    kubectl apply -f kubernetes/hpa.yaml
                '''
            }
        }
        stage('Verify Deployment') {
            steps {
                sh '''
                    if ! kubectl -n java-application rollout status deployment/java-application --timeout=300s; then
                        if [ -f .previous-deployment ]; then
                            kubectl -n java-application rollout undo deployment/java-application
                            kubectl -n java-application rollout status deployment/java-application --timeout=300s
                        fi
                        exit 1
                    fi
                    kubectl -n java-application get pods,svc,hpa
                '''
            }
        }
    }
    post {
        always {
            sh 'if [ -n "${IMAGE:-}" ]; then docker image rm "$IMAGE" || true; fi; rm -rf "$DOCKER_CONFIG" "$KUBECONFIG" .previous-deployment'
        }
    }
}
