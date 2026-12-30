
pipeline {
    agent any

    environment {
        // Docker image details
        REGISTRY = "localhost:5000"
        IMAGE_NAME = "secure-shop"
        IMAGE = "${REGISTRY}/${IMAGE_NAME}:${BUILD_NUMBER}"

        // Kubernetes configuration
        KUBECONFIG = "/var/lib/jenkins/.kube/config"
        NAMESPACE = "shop"
    }

    options {
        timestamps()
        disableConcurrentBuilds()
        buildDiscarder(logRotator(
            numToKeepStr: '10'
        ))
    }

    stages {

        // -----------------------------------------
        // 1. Git Checkout
        // -----------------------------------------

        stage('Checkout') {
            steps {
                echo "Checking out source code"
                checkout scm
            }
        }

        // -----------------------------------------
        // 2. Secret Scanning
        // -----------------------------------------

        stage('Secret Scan') {
            steps {
                echo "Scanning Git repository for secrets"

                sh '''
                    gitleaks git \
                    --no-banner \
                    --no-color \
                    --redact \
                    --verbose .
                '''
            }
        }

        // -----------------------------------------
        // 3. Python Unit Testing
        // -----------------------------------------

        stage('Unit Test') {
            steps {
                echo "Running Python unit tests"

                sh '''
                    cd app
                    python3 -m unittest -v
                '''
            }
        }

        // -----------------------------------------
        // 4. Kubernetes Configuration Scan
        // -----------------------------------------

        stage('Kubernetes Security Scan') {
            steps {
                echo "Scanning Kubernetes YAML files"

                sh '''
                    trivy config \
                    --severity HIGH,CRITICAL \
                    --exit-code 1 \
                    k8s/
                '''
            }
        }

        // -----------------------------------------
        // 5. Docker Image Build
        // -----------------------------------------

        stage('Docker Build') {
            steps {
                echo "Building Docker image"

                sh '''
                    docker build \
                    --build-arg VERSION=${BUILD_NUMBER} \
                    -t ${IMAGE} .
                '''
            }
        }

        // -----------------------------------------
        // 6. Container Image Security Scan
        // -----------------------------------------

        stage('Docker Image Scan') {
            steps {
                echo "Scanning Docker image vulnerabilities"

                sh '''
                    trivy image \
                    --scanners vuln \
                    --severity CRITICAL \
                    --exit-code 1 \
                    ${IMAGE}
                '''
            }
        }

        // -----------------------------------------
        // 7. Push Docker Image
        // -----------------------------------------

        stage('Docker Push') {
            steps {
                echo "Pushing image to local registry"

                sh '''
                    docker push ${IMAGE}
                '''
            }
        }

        // -----------------------------------------
        // 8. Kubernetes Deployment
        // -----------------------------------------

        stage('Kubernetes Deploy') {
            steps {
                echo "Deploying application to Kubernetes"

                sh '''
                    kubectl apply -f k8s/namespace.yaml

                    sed "s|IMAGE_FROM_JENKINS|${IMAGE}|g" \
                        k8s/shop.yaml | kubectl apply -f -

                    kubectl -n ${NAMESPACE} rollout status \
                        deployment/secure-shop \
                        --timeout=120s
                '''
            }
        }

        // -----------------------------------------
        // 9. Application Smoke Test
        // -----------------------------------------

        stage('Smoke Test') {
            steps {
                echo "Checking deployed application"

                sh '''
                    curl -fsS \
                    --retry 5 \
                    --retry-connrefused \
                    --retry-delay 3 \
                    http://localhost:30080/health
                '''
            }
        }
    }

    // ---------------------------------------------
    // Post Build Actions
    // ---------------------------------------------

    post {

        success {
            echo "=================================="
            echo "DEVSECOPS PIPELINE SUCCESSFUL"
            echo "Application deployed successfully"
            echo "Docker Image: ${IMAGE}"
            echo "=================================="
        }

        failure {
            echo "=================================="
            echo "DEVSECOPS PIPELINE FAILED"
            echo "Security or deployment check failed"
            echo "=================================="
        }

        always {
            echo "Pipeline execution completed"
        }
    }
}
