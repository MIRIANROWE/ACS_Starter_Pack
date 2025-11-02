pipeline {
  agent any

  options {
    timestamps()
    skipDefaultCheckout(false)
  }

  environment {
    SONARQUBE_SERVER = 'SonarQube'      // Jenkins Global Tool/Server name
    NODEJS = 'node20'                   // If you have a NodeJS tool in Jenkins
    JAVA_HOME = tool name: 'JDK21', type: 'jdk'
    PATH = "${JAVA_HOME}/bin:${PATH}"
  }

  triggers { pollSCM('@daily') }

  stages {
    stage('Checkout') {
      steps { checkout scm }
    }

    stage('Set Build Meta') {
      steps {
        script {
          BRANCH_NAME_SAFE = env.BRANCH_NAME ?: sh(returnStdout: true, script: 'git rev-parse --abbrev-ref HEAD').trim()
          currentBuild.displayName = "#${env.BUILD_NUMBER} ${BRANCH_NAME_SAFE}"
          echo "Branch: ${BRANCH_NAME_SAFE}"
        }
      }
    }

    stage('Backend - Build & Unit Tests') {
      when { anyOf { fileExists('backend/pom.xml'); fileExists('backend/build.gradle'); } }
      steps {
        dir('backend') {
          sh 'echo "Running backend build..."'
          sh 'if [ -f pom.xml ]; then mvn -B -DskipTests=false clean verify; fi'
          sh 'if [ -f build.gradle ]; then ./gradlew clean test build; fi'
        }
      }
      post {
        always { junit allowEmptyResults: true, testResults: 'backend/**/surefire-reports/*.xml' }
      }
    }

    stage('Frontend - Install & Tests') {
      when { expression { return fileExists('frontend/package.json') } }
      steps {
        dir('frontend') {
          withEnv(["PATH+NODE=${tool NODEJS}/bin"]) {
            sh 'npm ci || npm install'
            sh 'npm test -- --watch=false || true'
            sh 'npm run build || true'
          }
        }
      }
      post {
        always { junit allowEmptyResults: true, testResults: 'frontend/**/junit*.xml' }
      }
    }

    stage('Static Analysis - SonarQube') {
      steps {
        withSonarQubeEnv("${env.SONARQUBE_SERVER}") {
          sh '''
            if [ -f backend/sonar-project.properties ]; then
              sonar-scanner -Dproject.settings=backend/sonar-project.properties
            fi
            if [ -f frontend/sonar-project.properties ]; then
              sonar-scanner -Dproject.settings=frontend/sonar-project.properties
            fi
          '''
        }
      }
    }

    stage('Quality Gate') {
      steps {
        timeout(time: 3, unit: 'MINUTES') {
          script { waitForQualityGate abortPipeline: true }
        }
      }
    }

    stage('Package') {
      steps {
        sh 'echo "Packaging artifacts..."'
        sh 'mkdir -p dist && cp -r backend/target || true dist/backend || true'
        sh 'cp -r frontend/dist || true dist/frontend || true'
        stash name: 'dist', includes: 'dist/**'
      }
    }

    stage('Deploy') {
      when { anyOf { branch 'DEV'; branch 'QA'; branch 'PROD' } }
      steps {
        unstash 'dist'
        sh 'chmod +x scripts/deploy.sh && scripts/deploy.sh "$BRANCH_NAME"'
      }
    }

    stage('Smoke Test') {
      steps {
        sh 'chmod +x scripts/smoke.sh && scripts/smoke.sh "$BRANCH_NAME"'
      }
    }
  }

  post {
    always {
      archiveArtifacts artifacts: 'dist/**', allowEmptyArchive: true
    }
  }
}
