# DevSecOps Project Using Jenkins, Docker, Kubernetes and Terraform

## 1. About the Project

This is a beginner-friendly DevSecOps project. It shows how to build, test, scan, and deploy a Python web application using a Jenkins pipeline.

The main goal is to find security problems early and deploy the application safely.

AWS EC2 infrastructure is created using Terraform.

## 2. Tools Used

| Tool | Purpose |
|---|---|
| AWS EC2 | Runs the project |
| Terraform | Creates AWS infrastructure |
| Jenkins | Automates the pipeline |
| Git & GitHub | Stores source code |
| Docker | Builds application images |
| Kubernetes (K3s) | Runs application containers |
| Gitleaks | Finds exposed secrets |
| Trivy | Scans Docker images and Kubernetes files |
| Python | Application development |

## 3. Project Architecture

The project follows this process:

1. Developer pushes code to GitHub.
2. Jenkins gets the latest code.
3. Gitleaks checks for exposed secrets.
4. Python unit tests run.
5. Trivy scans Kubernetes configuration files.
6. Docker builds the application image.
7. Trivy scans the Docker image for security issues.
8. Jenkins pushes the image to a local Docker registry.
9. Kubernetes deploys the application.
10. Jenkins checks whether the application is working.

## 4. Project Structure

```text
devsecops-project/
│
├── app/
│   ├── app.py
│   └── test_app.py
│
├── k8s/
│   ├── namespace.yaml
│   └── shop.yaml
│
├── practice/
│   ├── Dockerfile-unsafe
│   ├── break-it.sh
│   └── shop-unsafe.yaml
│
├── scripts/
│   └── bootstrap.sh
│
├── terraform/
│   ├── versions.tf
│   ├── variables.tf
│   ├── main.tf
│   ├── outputs.tf
│   └── terraform.tfvars
│
├── Dockerfile
├── Jenkinsfile
├── .dockerignore
├── .gitignore
└── README.md
```

## 5. Application Details

The project contains a simple Python shopping application.

It provides two main endpoints:

- `/` – Opens the shopping application.
- `/health` – Checks whether the application is running.

The application runs on port `8000`.

## 6. Run the Application Locally

Clone the repository:

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
cd devsecops-project
```

Run the unit tests:

```bash
cd app
python3 -m unittest -v
```

Run the application:

```bash
python3 app.py
```

Open in your browser:

```text
http://localhost:8000
```

Health check:

```text
http://localhost:8000/health
```

## 7. Deploy AWS Infrastructure Using Terraform

The project uses Terraform to create an EC2 instance and its security group in the AWS Mumbai region.

Region:

```text
ap-south-1
```

### Step 1: Configure AWS

Configure your AWS credentials:

```bash
aws configure
```

### Step 2: Update Terraform Variables

Open:

```text
terraform/terraform.tfvars
```

Add your own values:

```hcl
aws_region       = "ap-south-1"
project_name     = "devsecops-jenkins-lab"
ami_id           = "ami-0a0081a88111d4715"
instance_type    = "t3.large"
key_name         = "YOUR_KEY_PAIR_NAME"
allowed_ssh_cidr = "YOUR_PUBLIC_IP/32"
allowed_web_cidr = "YOUR_PUBLIC_IP/32"
root_volume_size = 35
```

Use an existing EC2 key pair from the Mumbai region and replace the IP placeholders with your public IP.

### Step 3: Initialize Terraform

```bash
cd terraform
terraform init
```

### Step 4: Validate Terraform

```bash
terraform fmt -recursive
terraform validate
```

### Step 5: Check the Infrastructure Plan

```bash
terraform plan
```

### Step 6: Create AWS Infrastructure

```bash
terraform apply
```

Review the plan before confirming.

### Step 7: Get EC2 Details

```bash
terraform output
```

Terraform displays the EC2 public IP and application URLs.

## 8. Connect to EC2

Connect using SSH:

```bash
ssh -i YOUR_KEY.pem ubuntu@YOUR_EC2_PUBLIC_IP
```

Check the installed services:

```bash
sudo systemctl status jenkins
sudo systemctl status docker
sudo systemctl status k3s
```

Check Kubernetes:

```bash
kubectl get nodes
kubectl get pods -A
```

## 9. Jenkins Pipeline

The Jenkins pipeline automates the complete application deployment process.

Pipeline stages:

| Stage | Description |
|---|---|
| Checkout | Downloads code from GitHub |
| Secret Scan | Finds exposed secrets using Gitleaks |
| Unit Test | Runs Python tests |
| Kubernetes Security Scan | Scans Kubernetes YAML files using Trivy |
| Docker Build | Creates the Docker image |
| Docker Image Scan | Checks the image for vulnerabilities |
| Docker Push | Pushes the image to the local registry |
| Kubernetes Deploy | Deploys the application |
| Smoke Test | Checks the application health endpoint |

## 10. Access the Application

After a successful deployment, open:

```text
http://YOUR_EC2_PUBLIC_IP:30080
```

Health check:

```text
http://YOUR_EC2_PUBLIC_IP:30080/health
```

Jenkins dashboard:

```text
http://YOUR_EC2_PUBLIC_IP:8080
```

Access is restricted by the IP address configured in the Terraform security group.

## 11. Security Features

This project includes the following security practices:

- Gitleaks scans the Git repository for exposed secrets.
- Trivy scans Kubernetes configuration files.
- Trivy checks Docker images for vulnerabilities.
- Docker runs the application as a non-root user.
- Kubernetes containers use security restrictions.
- SSH and web access are restricted to the configured IP address.
- EC2 requires IMDSv2.
- EBS root storage is encrypted.

## 12. Clean Up AWS Resources

When you finish practising, remove the AWS resources created by Terraform:

```bash
cd terraform
terraform destroy
```

Confirm the operation after reviewing the resources.

**Note:** This command deletes the infrastructure managed by this Terraform configuration. Back up anything you need before destroying it.

## 13. What I Learned

Through this project, I practised:

- Creating AWS infrastructure using Terraform.
- Configuring Jenkins pipelines.
- Building Docker images.
- Deploying applications using Kubernetes.
- Scanning source code for exposed secrets.
- Checking Docker images for vulnerabilities.
- Automating application deployment.
- Understanding basic DevSecOps practices.

## Author

**Aniket Mulik**

Cloud & DevOps Engineer

GitHub: https://github.com/aniketm11

LinkedIn: https://linkedin.com/in/aniket-m-629b68436