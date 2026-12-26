pipeline {
    agent any

    environment {
        DOCKERHUB_USER = 'hamadkhanmomand'
        IMAGE_NAME     = 'submission-portal'
        IMAGE_TAG      = "${env.GIT_COMMIT ? env.GIT_COMMIT.take(7) : 'latest'}"
        PATH           = "C:\\Users\\Usman's Pc\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin;${env.PATH}"
        DOCKER_CONFIG  = "C:\\Users\\Usman's Pc\\.docker"
    }

    stages {
        stage('Tool Check') {
            steps {
                bat 'docker version'
                bat 'docker compose version'
            }
        }

        stage('Build') {
            steps {
                bat "docker build -t ${IMAGE_NAME}:${IMAGE_TAG} ."
            }
        }

        stage('Test with Docker') {
            steps {
                bat "docker run --rm -v \"%WORKSPACE%\":/out ${IMAGE_NAME}:${IMAGE_TAG} pytest -v --junitxml=/out/docker-results.xml"
            }
        }

        stage('Test with Compose') {
            steps {
                bat 'docker compose run --rm test'
            }
        }

        stage('Push to Docker Hub') {
            steps {
                withCredentials([usernamePassword(credentialsId: 'dockerhub-creds', usernameVariable: 'DOCKER_USER', passwordVariable: 'DOCKER_PASS')]) {
                    bat 'powershell -Command "$env:DOCKER_PASS | docker login -u $env:DOCKER_USER --password-stdin"'
                    bat "docker tag ${IMAGE_NAME}:${IMAGE_TAG} ${DOCKERHUB_USER}/${IMAGE_NAME}:${IMAGE_TAG}"
                    bat "docker tag ${IMAGE_NAME}:${IMAGE_TAG} ${DOCKERHUB_USER}/${IMAGE_NAME}:latest"
                    bat "docker push ${DOCKERHUB_USER}/${IMAGE_NAME}:${IMAGE_TAG}"
                    bat "docker push ${DOCKERHUB_USER}/${IMAGE_NAME}:latest"
                    bat "docker logout"
                }
            }
        }

        stage('Deploy') {
            steps {
                bat 'docker compose up -d --no-build portal'
            }
        }

        stage('Health Check') {
            steps {
                bat 'powershell -Command "for ($i=0; $i -lt 12; $i++) { try { $r = Invoke-WebRequest -Uri http://localhost:5000/ -UseBasicParsing -TimeoutSec 5; if ($r.StatusCode -eq 200) { Write-Host \'Health Check PASSED: HTTP 200\'; exit 0 } } catch {} Start-Sleep -Seconds 3 }; Write-Error \'Health Check FAILED\'; exit 1"'
            }
        }
    }

    post {
        always {
            junit allowEmptyResults: true, testResults: 'docker-results.xml'
        }
    }
}