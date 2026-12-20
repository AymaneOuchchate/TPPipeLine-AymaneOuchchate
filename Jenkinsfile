pipeline {
    agent { label 'maven-docker-tp' }

    options {
        skipDefaultCheckout(true)
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '10'))
        timeout(time: 15, unit: 'MINUTES')
    }

    parameters {
        booleanParam(name: 'SEND_SLACK', defaultValue: false, description: 'Envoyer la notification au canal configuré dans Jenkins.')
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
        always {
            script {
                def notification = groovy.json.JsonOutput.toJson([
                    text: "Jenkins | ${env.JOB_NAME} #${env.BUILD_NUMBER} | ${currentBuild.currentResult} | ${env.BUILD_URL}",
                    unfurl_links: false,
                    unfurl_media: false
                ])
                writeFile file: 'slack-notification.json', text: notification, encoding: 'UTF-8'
                archiveArtifacts artifacts: 'slack-notification.json'

                if (params.SEND_SLACK) {
                    withCredentials([string(credentialsId: 'slack-webhook-tp', variable: 'SLACK_WEBHOOK_URL')]) {
                        sh '''
                            set +x
                            case "$SLACK_WEBHOOK_URL" in
                                https://hooks.slack.com/services/*) ;;
                                *) echo 'Un webhook Slack est attendu dans les identifiants Jenkins.' >&2; exit 1 ;;
                            esac
                            response=$(curl --fail --silent --max-time 15 \
                                --header 'Content-Type: application/json; charset=utf-8' \
                                --data-binary @slack-notification.json \
                                --url "$SLACK_WEBHOOK_URL") || {
                                echo 'La notification Slack a échoué.' >&2
                                exit 1
                            }
                            if [ "$response" != ok ]; then
                                echo 'Slack a renvoyé une réponse inattendue.' >&2
                                exit 1
                            fi
                            echo 'Notification Slack acceptée.'
                        '''
                    }
                } else {
                    echo 'Mode aperçu : la notification Slack est archivée sans envoi.'
                }
            }
        }
        success { echo 'Pipeline terminee avec succes.' }
        failure { echo 'Echec : consulter la console et les resultats des tests.' }
    }
}
