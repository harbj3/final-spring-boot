pipeline {
    agent any

    tools {
        maven '3.9.11'
    }

    stages {
        stage('Checkout') {
            steps {
                git branch: 'main', url: 'https://github.com/harbj3/final-spring-boot.git'
            }
        }

        stage('Build JAR') {
            steps {
                sh 'mvn clean package -DskipTests'
                sh 'ls -lh target'
            }
        }

        stage('Archive') {
            steps {
                archiveArtifacts artifacts: 'target/*.jar', fingerprint: true
            }
        }

        stage('Push to Nexus') {
            steps {
                nexusArtifactUploader(
                    nexusVersion: 'nexus3',
                    protocol: 'http',
                    nexusUrl: 'nexus:8081',
                    groupId: 'com.example',
                    version: "1.0.${BUILD_NUMBER}",
                    repository: 'maven-releases',
                    credentialsId: 'nexus-creds',
                    artifacts: [
                        [artifactId: 'spring-boot-complete',
                         classifier: '',
                         file: 'target/spring-boot-complete-0.0.1-SNAPSHOT.jar',
                         type: 'jar']
                    ]
                )
            }
        }
    }

    post {
        success {
            echo 'Build successful! The jar was pushed to Nexus.'
        }
        failure {
            echo 'Build failed!'
        }
    }
}
