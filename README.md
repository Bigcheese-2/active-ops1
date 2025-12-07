# Active Ops - Cloud Infrastructure Automation

A fully automated Node.js application deployment pipeline that provisions AWS infrastructure (VPC and EKS cluster) using Terraform and deploys a containerized Express.js application to Kubernetes.

## 📋 Overview

This project demonstrates end-to-end infrastructure automation:
- **Infrastructure as Code**: Terraform modules for AWS VPC and EKS cluster
- **Containerization**: Docker-based application packaging
- **Orchestration**: Kubernetes deployment with LoadBalancer service
- **Automation**: One-command deployment, testing, and cleanup scripts

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    AWS Cloud                            │
│                                                         │
│  ┌──────────────────────────────────────────────────┐  │
│  │              VPC (10.0.0.0/16)                   │  │
│  │                                                  │  │
│  │  ┌──────────────┐      ┌──────────────┐         │  │
│  │  │ Public Subnet│      │Private Subnet│         │  │
│  │  │ 10.0.101.0/24│      │ 10.0.1.0/24  │         │  │
│  │  └──────────────┘      └──────────────┘         │  │
│  │                                                  │  │
│  │  ┌──────────────────────────────────────────┐   │  │
│  │  │      EKS Cluster (active-app-cluster)    │   │  │
│  │  │                                          │   │  │
│  │  │  ┌────────────────────────────────────┐ │   │  │
│  │  │  │  Kubernetes Deployment (2 replicas)│ │   │  │
│  │  │  │  ┌──────────┐    ┌──────────┐     │ │   │  │
│  │  │  │  │  Pod 1   │    │  Pod 2   │     │ │   │  │
│  │  │  │  │ :8080    │    │ :8080    │     │ │   │  │
│  │  │  │  └──────────┘    └──────────┘     │ │   │  │
│  │  │  └────────────────────────────────────┘ │   │  │
│  │  │                                          │   │  │
│  │  │  ┌────────────────────────────────────┐ │   │  │
│  │  │  │  LoadBalancer Service               │ │   │  │
│  │  │  │  Port 80 → 8080                    │ │   │  │
│  │  │  └────────────────────────────────────┘ │   │  │
│  │  └──────────────────────────────────────────┘   │  │
│  └──────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────┘
```

## 🚀 Features

- **Express.js API**: Simple REST endpoint returning JSON with timestamp
- **Docker Containerization**: Lightweight Alpine-based Node.js image
- **AWS VPC**: Custom VPC with public/private subnets across 2 availability zones
- **EKS Cluster**: Managed Kubernetes cluster with auto-scaling node groups
- **Automated Deployment**: Single-command deployment script
- **Health Checks**: Automated testing script with retry logic
- **Cleanup Script**: Safe infrastructure teardown

## 📦 Project Structure

```
active-ops1/
├── index.js                 # Express.js application
├── package.json             # Node.js dependencies
├── Dockerfile               # Container image definition
├── deploy.sh                # Automated deployment script
├── test.sh                  # Automated testing script
├── cleanup.sh               # Infrastructure cleanup script
├── k8s/
│   ├── deployment.yaml      # Kubernetes deployment manifest
│   └── service.yaml         # Kubernetes LoadBalancer service
└── terraform/
    └── main.tf              # Terraform infrastructure configuration
```

## 🔧 Prerequisites

Before deploying, ensure you have the following installed and configured:

1. **AWS CLI** - Configured with appropriate credentials
   ```bash
   aws configure
   ```

2. **Terraform** (>= 1.0)
   ```bash
   terraform version
   ```

3. **kubectl** - Kubernetes command-line tool
   ```bash
   kubectl version --client
   ```

4. **Docker** - For building container images (optional, uses pre-built image)
   ```bash
   docker --version
   ```

5. **Node.js** (>= 18) - For local development
   ```bash
   node --version
   ```

6. **AWS Permissions**: Your AWS credentials must have permissions for:
   - EC2 (VPC, subnets, security groups)
   - EKS (cluster creation, node groups)
   - IAM (for EKS service roles)
   - ELB (for LoadBalancer services)

## 🚀 Quick Start

### 1. Clone and Setup

```bash
cd active-ops1
npm install
```

### 2. Deploy Everything

The deployment script automates the entire process:

```bash
./deploy.sh
```

This script will:
1. Initialize and apply Terraform to create VPC and EKS cluster
2. Configure `kubectl` to connect to the EKS cluster
3. Deploy the application to Kubernetes
4. Wait for the LoadBalancer to be ready
5. Run automated tests

**Note**: The entire deployment process takes approximately 10-15 minutes (EKS cluster creation is the longest step).

### 3. Test the Application

Run the automated test script:

```bash
./test.sh
```

Or manually test the endpoint:

```bash
# Get the LoadBalancer URL
kubectl get svc activeapp-service -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'

# Test the endpoint
curl http://<loadbalancer-hostname>
```

Expected response:
```json
{
  "message": "Automate all the things now now fast!",
  "timestamp": 1234567890
}
```

### 4. Cleanup

To destroy all AWS resources:

```bash
./cleanup.sh
```

**Warning**: This will destroy the entire infrastructure including the EKS cluster and VPC.

## 📝 Manual Deployment Steps

If you prefer to run steps manually:

### Step 1: Provision Infrastructure

```bash
cd terraform
terraform init
terraform apply
cd ..
```

### Step 2: Configure kubectl

```bash
aws eks update-kubeconfig --region us-east-1 --name active-app-cluster
```

### Step 3: Deploy Application

```bash
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
```

### Step 4: Verify Deployment

```bash
# Check pods
kubectl get pods

# Check service
kubectl get svc activeapp-service

# Get LoadBalancer URL
kubectl get svc activeapp-service -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'
```

## 🔍 Application Details

### API Endpoint

- **Path**: `/`
- **Method**: `GET`
- **Port**: `8080` (internal), `80` (external via LoadBalancer)
- **Response**: JSON with message and Unix timestamp

### Container Image

The deployment uses a pre-built Docker image:
- **Image**: `docker.io/yemishabi/active-app:latest`
- **Base**: `node:18-alpine`
- **Port**: `8080`

To build your own image:

```bash
docker build -t your-registry/active-app:latest .
docker push your-registry/active-app:latest
```

Then update `k8s/deployment.yaml` with your image name.

## 🏗️ Infrastructure Details

### VPC Configuration

- **CIDR**: `10.0.0.0/16`
- **Availability Zones**: `us-east-1a`, `us-east-1b`
- **Public Subnets**: `10.0.101.0/24`, `10.0.102.0/24`
- **Private Subnets**: `10.0.1.0/24`, `10.0.2.0/24`
- **NAT Gateway**: Single NAT gateway for cost optimization

### EKS Configuration

- **Cluster Name**: `active-app-cluster`
- **Kubernetes Version**: `1.31`
- **Node Group**: 
  - Instance Type: `t3.small`
  - Min Size: `1`
  - Max Size: `2`
  - Desired Size: `1`
- **Public Endpoint**: Enabled

## 🧪 Testing

The `test.sh` script includes:
- LoadBalancer URL detection
- Retry logic (up to 20 attempts with 10s intervals)
- HTTP status code validation
- Response content validation

Run tests:
```bash
./test.sh
```

## 🐛 Troubleshooting

### Terraform Registry Connection Issues

If you encounter errors like:
```
Error: Error accessing remote module registry
Failed to retrieve available versions for module "vpc"
```

**Solutions**:
1. Check your internet connection
2. Verify DNS resolution: `nslookup registry.terraform.io`
3. Try using a VPN if behind a firewall
4. Use Terraform module caching:
   ```bash
   export TF_PLUGIN_CACHE_DIR="$HOME/.terraform.d/plugin-cache"
   ```

### EKS Cluster Not Ready

If the cluster takes longer than expected:
```bash
# Check cluster status
aws eks describe-cluster --name active-app-cluster --region us-east-1

# Check node group status
aws eks describe-nodegroup --cluster-name active-app-cluster --nodegroup-name green --region us-east-1
```

### Pods Not Starting

```bash
# Check pod status
kubectl get pods

# Check pod logs
kubectl logs <pod-name>

# Describe pod for events
kubectl describe pod <pod-name>
```

### LoadBalancer Not Getting IP

AWS LoadBalancers can take 2-5 minutes to provision:
```bash
# Watch service status
kubectl get svc activeapp-service -w

# Check service events
kubectl describe svc activeapp-service
```

### kubectl Connection Issues

```bash
# Verify AWS credentials
aws sts get-caller-identity

# Reconfigure kubectl
aws eks update-kubeconfig --region us-east-1 --name active-app-cluster

# Test connection
kubectl get nodes
```

## 💰 Cost Considerations

This setup uses:
- **EKS Cluster**: ~$0.10/hour
- **EC2 t3.small**: ~$0.0208/hour
- **NAT Gateway**: ~$0.045/hour + data transfer
- **LoadBalancer**: ~$0.0225/hour + data transfer

**Estimated monthly cost**: ~$140-200/month (depending on usage)

To reduce costs:
- Use `t3.micro` instances (may have performance issues)
- Use single availability zone
- Destroy infrastructure when not in use

## 📚 Additional Resources

- [Terraform AWS VPC Module](https://github.com/terraform-aws-modules/terraform-aws-vpc)
- [Terraform AWS EKS Module](https://github.com/terraform-aws-modules/terraform-aws-eks)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [AWS EKS Documentation](https://docs.aws.amazon.com/eks/)

## 📄 License

ISC

## 👤 Author

Active Tech Operations

---

**Note**: Remember to run `./cleanup.sh` when you're done to avoid unnecessary AWS charges!

