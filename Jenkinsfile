pipeline {
    agent any

    options {
        skipDefaultCheckout(true)
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '10'))
        timeout(time: 15, unit: 'MINUTES')
    }

    stages {
        stage('Checkout') {
            steps {
                deleteDir()
                checkout scm
            }
        }
        stage('Environnement') {
            steps {
                script {
                    if (isUnix()) {
                        sh 'java -version && mvn -version'
                    } else {
                        bat 'java -version && call mvn -version'
                    }
                }
            }
        }
        stage('Compilation') {
            steps {
                script {
                    if (isUnix()) {
                        sh 'mvn -B -ntp clean compile'
                    } else {
                        bat 'call mvn -B -ntp clean compile'
                    }
                }
            }
        }
        stage('Tests') {
            steps {
                script {
                    if (isUnix()) {
                        sh 'mvn -B -ntp test'
                    } else {
                        bat 'call mvn -B -ntp test'
                    }
                }
            }
            post {
                always {
                    junit testResults: 'target/surefire-reports/TEST-*.xml', allowEmptyResults: false
                }
            }
        }
        stage('Packaging') {
            steps {
                script {
                    // Les tests ont déjà réussi dans l'étape précédente.
                    if (isUnix()) {
                        sh 'mvn -B -ntp -DskipTests package'
                    } else {
                        bat 'call mvn -B -ntp -DskipTests package'
                    }
                }
            }
        }
        stage('Execution') {
            steps {
                script {
                    if (isUnix()) {
                        sh 'java -jar target/jenkins-pipeline-1.0.0.jar'
                    } else {
                        bat 'java -jar target/jenkins-pipeline-1.0.0.jar'
                    }
                }
            }
        }
        stage('Archivage') {
            steps {
                archiveArtifacts artifacts: 'target/jenkins-pipeline-1.0.0.jar', fingerprint: true
            }
        }
    }
    post {
        success { echo 'Pipeline terminee avec succes.' }
        failure { echo 'Echec : consulter la console et les resultats des tests.' }
    }
}
