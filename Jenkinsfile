
pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Terraform Init') {
            steps {
                sh 'terraform init'
            }
        }

        stage('Terraform Plan and Apply') {
            steps {
                withCredentials([
                    sshUserPrivateKey(
                        credentialsId: 'ec2-ssh-key',
                        keyFileVariable: 'SSH_KEY'
                    )
                ]) {
                    withEnv(["TF_VAR_private_key_path=${SSH_KEY}"]) {
                        sh 'terraform plan -out=tfplan'
                        sh 'terraform apply -auto-approve tfplan'
                    }
                }
            }
        }

        stage('Wait and Test Website') {
            steps {
                script {
                    env.INSTANCE_IP = sh(
                        returnStdout: true,
                        script: 'terraform output -raw instance_public_ip'
                    ).trim()
                }

                sh 'curl --retry 10 --retry-delay 10 --retry-connrefused --fail http://${INSTANCE_IP}:80'
            }
        }

        stage('Display Website') {
            steps {
                echo 'Website deployed successfully!'
                sh 'echo http://${INSTANCE_IP}'
            }
        }
    }
}
