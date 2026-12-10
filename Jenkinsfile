pipeline {
    agent any

    environment {
        TF_VAR_aws_region    = 'us-east-1'
        TF_VAR_ami_id        = 'ami-0f9601fd6d013c5fe'
        TF_VAR_instance_type = 't2.micro'
        TF_VAR_key_name      = 'terraform-jenkins-key'
        TF_VAR_my_ip         = '18.206.135.58/32'
    }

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

        stage('Verify Website') {
            steps {
                script {
                    env.WEBSITE_URL = sh(
                        returnStdout: true,
                        script: 'terraform output -raw website_url'
                    ).trim()
                }

                sh 'curl --retry 10 --retry-delay 10 --retry-connrefused --fail "$WEBSITE_URL"'
            }
        }

        stage('Display Website URL') {
            steps {
                echo "Website deployed: ${env.WEBSITE_URL}"
            }
        }
    }
}

