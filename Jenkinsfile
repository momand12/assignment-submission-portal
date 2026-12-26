pipeline {
    agent any

environment {
        IMAGE_NAME    = 'submission-portal'
        IMAGE_TAG     = "${env.GIT_COMMIT ? env.GIT_COMMIT.take(7) : 'latest'}"
        PATH          = "C:\\Users\\Usman's Pc\\AppData\\Local\\Programs\\DockerDesktop\\resources\\bin;${env.PATH}"
        DOCKER_CONFIG = "C:\\Users\\Usman's Pc\\.docker"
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
                bat "set IMAGE_TAG=${IMAGE_TAG} && docker compose run --rm test"
            }
        }

        stage('Deploy') {
            steps {
                bat "set IMAGE_TAG=${IMAGE_TAG} && docker compose up -d --no-build portal"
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