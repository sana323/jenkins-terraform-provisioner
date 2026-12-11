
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

        stage('Terraform Validate') {
            steps {
                sh 'terraform validate'
            }
        }

        stage('Check SSH Key') {
            steps {
                withCredentials([
                    sshUserPrivateKey(
                        credentialsId: 'ec2-ssh-key',
                        keyFileVariable: 'SSH_KEY'
                    )
                ]) {
                    sh '''
                        ssh-keygen -y -f "$SSH_KEY" > /dev/null
                        echo "SSH key is valid"
                    '''
                }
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
                    sh '''
                        export TF_VAR_private_key_path="$SSH_KEY"
                        terraform plan -out=tfplan
                        terraform apply -auto-approve tfplan
                    '''
                }
            }
        }

        stage('Verify Website') {
            steps {
                script {
                    env.WEBSITE_URL = sh(
                        returnStdout: true,
                        script: 'terraform output -raw website_url'
                    ).trim()
                }

                sh '''
                    curl --retry 10 \
                         --retry-delay 10 \
                         --retry-connrefused \
                         --fail "$WEBSITE_URL"
                '''
            }
        }

        stage('Display Website URL') {
            steps {
                echo "Website deployed: ${env.WEBSITE_URL}"
            }
        }
    }
}

