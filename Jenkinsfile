pipeline {
    agent { label 'maven-docker-tp' }

    options {
        skipDefaultCheckout(true)
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '10'))
        timeout(time: 15, unit: 'MINUTES')
    }

    parameters {
        booleanParam(name: 'USE_LOCAL_BUNDLE', defaultValue: false, description: 'Utiliser la copie locale de la branche dans le conteneur Maven.')
    }

    environment {
        SONAR_HOST_URL = 'http://sonarqube:9000'
    }

    stages {
        stage('Checkout') {
            steps {
                deleteDir()
                script {
                    if (params.USE_LOCAL_BUNDLE) {
                        sh 'git clone --branch SonarQubePipeLine-OuchchateAymane /tmp/tppipeline-sonarqube.bundle .'
                    } else {
                        checkout scm
                    }
                }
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
        stage('Analyse SAST et Quality Gate') {
            steps {
                withCredentials([string(credentialsId: 'sonarqube-tppipeline-aymaneouchchate', variable: 'SONAR_TOKEN')]) {
                    sh '''
                        set +x
                        mvn -B -ntp org.sonarsource.scanner.maven:sonar-maven-plugin:3.11.0.3922:sonar \
                            -Dsonar.host.url="$SONAR_HOST_URL" \
                            -Dsonar.login="$SONAR_TOKEN" \
                            -Dsonar.qualitygate.wait=true \
                            -Dsonar.qualitygate.timeout=300
                    '''
                }
            }
            post {
                always {
                    archiveArtifacts artifacts: 'target/sonar/report-task.txt', allowEmptyArchive: true
                }
            }
        }
    }
    post {
        success { echo 'Pipeline terminee avec succes.' }
        failure { echo 'Echec : consulter la console et les resultats des tests.' }
    }
}
