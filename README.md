# AWS EC2 Automation Using Terraform and Jenkins

## Project Overview

This project demonstrates automated AWS infrastructure provisioning and website deployment using Terraform, Jenkins, GitHub, and GitHub Webhooks.

Terraform provisions an Ubuntu EC2 instance, configures its Security Group, installs Nginx, and deploys website content.

Jenkins automates the Terraform workflow, while GitHub Webhooks trigger the Jenkins pipeline whenever changes are pushed to the repository.

## Technologies Used

- AWS EC2
- AWS Security Groups
- Amazon S3 (Terraform Remote State)
- Terraform
- Jenkins
- GitHub and GitHub Webhooks
- Ubuntu Linux
- Nginx

## Architecture


GitHub Repository
       |
       v
 GitHub Webhook
       |
       v
 Jenkins Pipeline
       |
       v
    Terraform
       |
       v
   AWS EC2
       |
       v
  Install Nginx
       |
       v
 Deploy Website
       |
       v
  Website Live


## Project Features

- Automated EC2 provisioning using Terraform.
- Automatic Nginx installation and configuration.
- Remote Terraform state management using Amazon S3.
- Jenkins pipeline for automated deployment.
- GitHub Webhook integration for automatic builds.
- Website content managed directly inside `main.tf`.
- Automatic website updates when HTML content changes, without recreating the EC2 instance.

## How It Works

1. Developer modifies the website content in `main.tf`.
2. Changes are pushed to the GitHub repository.
3. GitHub Webhook triggers Jenkins automatically.
4. Jenkins executes Terraform initialization, validation, planning, and deployment.
5. Terraform detects website content changes using SHA256.
6. Updated content is deployed to the existing EC2 instance.
7. Jenkins verifies the website using `curl`.

## Website Access

Access the deployed website using:


http://YOUR-EC2-PUBLIC-IP

## Learning Outcomes

- Infrastructure as Code (IaC).
- AWS infrastructure provisioning.
- Terraform remote state management.
- Jenkins CI/CD pipeline.
- GitHub Webhook integration.
- Automated website deployment.

## Conclusion

This project demonstrates an end-to-end CI/CD workflow where GitHub, Jenkins, Terraform, and AWS work together to automate infrastructure provisioning and website deployment with minimal manual intervention.
