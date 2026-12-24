pipeline {
  agent any

  options {
    buildDiscarder(logRotator(numToKeepStr: '10'))
    disableConcurrentBuilds()
    timestamps()
  }

  tools {
    nodejs 'nodejs20'
  }

  environment {
    DOCKERHUB_USER = 'srinutechguru'
    FRONTEND_IMG   = "${DOCKERHUB_USER}/cap01-frontend"
    BACKEND_IMG    = "${DOCKERHUB_USER}/cap01-backend"
    IMAGE_TAG      = "v1.0.${BUILD_NUMBER}"
    SONAR_HOST     = 'http://localhost:9000'
    NEXUS_URL      = 'http://localhost:8081/repository/raw-hosted'
    GIT_REPO       = 'https://github.com/srinutechguru/p11-cap01-enterprise-ecommerce-3tier.git'
    SLACK_CHANNEL  = '#srinutechguru-cicd'
  }

  stages {
    stage('1. Checkout') {
      steps {
        git branch: 'main', url: "${GIT_REPO}"
      }
    }

    stage('2. Unit Tests & Syntax Check') {
      steps {
        dir('app/backend') {
          sh 'npm ci || npm install'
          sh 'npm test'
          sh 'node --check server.js'
        }
      }
    }

    stage('3. SonarQube Scan & Quality Gate') {
      steps {
        withCredentials([string(credentialsId: 'sonarqube-token', variable: 'SONAR_TOKEN')]) {
          sh """
            sonar-scanner \
              -Dsonar.projectKey=p11-cap01-ecommerce \
              -Dsonar.sources=app \
              -Dsonar.host.url=${SONAR_HOST} \
              -Dsonar.login=\$SONAR_TOKEN || true
          """
        }
        timeout(time: 3, unit: 'MINUTES') {
          waitForQualityGate abortPipeline: false
        }
      }
    }

    stage('4. Archive Artifact to Nexus') {
      steps {
        sh "tar -czf cap01-${IMAGE_TAG}.tar.gz app/ database/"
        withCredentials([usernamePassword(credentialsId: 'nexus-creds', usernameVariable: 'NX_USER', passwordVariable: 'NX_PASS')]) {
          sh "curl -sf -u \$NX_USER:\$NX_PASS --upload-file cap01-${IMAGE_TAG}.tar.gz ${NEXUS_URL}/cap01-${IMAGE_TAG}.tar.gz || true"
        }
      }
    }

    stage('5. Build & Trivy Scan Images') {
      steps {
        sh "docker build -t ${FRONTEND_IMG}:${IMAGE_TAG} -t ${FRONTEND_IMG}:latest ./app/frontend"
        sh "docker build -t ${BACKEND_IMG}:${IMAGE_TAG} -t ${BACKEND_IMG}:latest ./app/backend"
        sh "trivy image --severity HIGH,CRITICAL --exit-code 0 ${FRONTEND_IMG}:${IMAGE_TAG}"
        sh "trivy image --severity HIGH,CRITICAL --exit-code 0 ${BACKEND_IMG}:${IMAGE_TAG}"
      }
    }

    stage('6. Push to Docker Hub') {
      steps {
        withCredentials([usernamePassword(credentialsId: 'dockerhub-creds', usernameVariable: 'DH_USER', passwordVariable: 'DH_PASS')]) {
          sh 'echo "$DH_PASS" | docker login -u "$DH_USER" --password-stdin'
          sh "docker push ${FRONTEND_IMG}:${IMAGE_TAG} && docker push ${FRONTEND_IMG}:latest"
          sh "docker push ${BACKEND_IMG}:${IMAGE_TAG} && docker push ${BACKEND_IMG}:latest"
        }
      }
    }

    stage('7. Deploy to dev') {
      steps {
        withCredentials([file(credentialsId: 'kind-cka-kubeconfig', variable: 'KUBECONFIG')]) {
          sh "./scripts/promote.sh dev ${IMAGE_TAG}"
          sh 'kubectl apply -k k8s/overlays/dev'
          sh 'kubectl rollout status deployment/backend -n cap01-dev --timeout=120s'
          sh 'kubectl rollout status deployment/frontend -n cap01-dev --timeout=120s'
        }
      }
    }

    stage('8. Promote to qa') {
      steps {
        input message: "Approve promotion of ${IMAGE_TAG} to QA (cap01-qa)?", ok: 'Promote to QA'
        withCredentials([file(credentialsId: 'kind-cka-kubeconfig', variable: 'KUBECONFIG')]) {
          sh "./scripts/promote.sh qa ${IMAGE_TAG}"
          sh 'kubectl apply -k k8s/overlays/qa'
          sh 'kubectl rollout status deployment/backend -n cap01-qa --timeout=120s'
        }
      }
    }

    stage('9. Promote to perf') {
      steps {
        input message: "Approve promotion of ${IMAGE_TAG} to PERF (cap01-perf)?", ok: 'Promote to PERF'
        withCredentials([file(credentialsId: 'kind-cka-kubeconfig', variable: 'KUBECONFIG')]) {
          sh "./scripts/promote.sh perf ${IMAGE_TAG}"
          sh 'kubectl apply -k k8s/overlays/perf'
          sh 'kubectl rollout status deployment/backend -n cap01-perf --timeout=120s'
        }
      }
    }

    stage('10. Promote to uat') {
      steps {
        input message: "Approve promotion of ${IMAGE_TAG} to UAT (cap01-uat)?", ok: 'Promote to UAT'
        withCredentials([file(credentialsId: 'kind-cka-kubeconfig', variable: 'KUBECONFIG')]) {
          sh "./scripts/promote.sh uat ${IMAGE_TAG}"
          sh 'kubectl apply -k k8s/overlays/uat'
          sh 'kubectl rollout status deployment/backend -n cap01-uat --timeout=120s'
        }
      }
    }

    stage('11. Promote to pre-prod') {
      steps {
        input message: "Approve promotion of ${IMAGE_TAG} to PRE-PROD (cap01-pre-prod)?", ok: 'Promote to PRE-PROD'
        withCredentials([file(credentialsId: 'kind-cka-kubeconfig', variable: 'KUBECONFIG')]) {
          sh "./scripts/promote.sh pre-prod ${IMAGE_TAG}"
          sh 'kubectl apply -k k8s/overlays/pre-prod'
          sh 'kubectl rollout status deployment/backend -n cap01-pre-prod --timeout=120s'
        }
      }
    }

    stage('12. Promote to prod') {
      steps {
        input message: "Approve FINAL promotion of ${IMAGE_TAG} to PROD (cap01-prod)?", ok: 'Deploy PROD'
        withCredentials([file(credentialsId: 'kind-cka-kubeconfig', variable: 'KUBECONFIG')]) {
          sh "./scripts/promote.sh prod ${IMAGE_TAG}"
          sh 'kubectl apply -k k8s/overlays/prod'
          sh 'kubectl rollout status deployment/backend -n cap01-prod --timeout=120s'
          sh 'kubectl rollout status deployment/frontend -n cap01-prod --timeout=120s'
        }
      }
    }
  }

  post {
    success {
      withCredentials([string(credentialsId: 'slack-webhook-url', variable: 'SLACK_WEBHOOK')]) {
        sh """
          curl -sf -X POST -H 'Content-type: application/json' \
            --data '{"text":"✅ [SUCCESS] cap01-ecommerce ${IMAGE_TAG} pipeline completed (#${BUILD_NUMBER})"}' \
            "\$SLACK_WEBHOOK" || true
        """
      }
    }
    failure {
      withCredentials([string(credentialsId: 'slack-webhook-url', variable: 'SLACK_WEBHOOK')]) {
        sh """
          curl -sf -X POST -H 'Content-type: application/json' \
            --data '{"text":"🚨 [FAILED] cap01-ecommerce ${IMAGE_TAG} failed at build #${BUILD_NUMBER} — check Jenkins logs."}' \
            "\$SLACK_WEBHOOK" || true
        """
      }
    }
    always {
      cleanWs()
    }
  }
}
