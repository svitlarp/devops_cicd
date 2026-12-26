# Lesson 7: Django on AWS EKS with Terraform and Helm

## What is created

- **S3 + DynamoDB**: Terraform state storage and locking
- **VPC**: 3 public and 3 private subnets, Internet Gateway, 3 NAT Gateways
- **ECR**: repository for the Django Docker image
- **EKS**: cluster with a managed node group and metrics-server
- **Helm chart** `charts/django-app`: Deployment, LoadBalancer Service, ConfigMap, Secret, HPA (2-6 pods, CPU 70%)

The database is not part of this task.

## Requirements

AWS CLI (configured), Terraform, kubectl, Helm, Docker.

## 1. Infrastructure

On the first run the S3 bucket does not exist yet, so keep `backend.tf` empty:

```bash
terraform init
terraform plan
terraform apply
```

Then add the S3 backend to `backend.tf` and move the state:

```hcl
terraform {
  backend "s3" {
    bucket         = "lesson5-s3-tfstate"
    key            = "lesson7/terraform.tfstate"
    region         = "eu-north-1"
    dynamodb_table = "lesson5-dynamodb-tfstate"
    encrypt        = true
  }
}
```

```bash
terraform init -migrate-state
```

## 2. Connect to the cluster

```bash
aws eks update-kubeconfig --region eu-north-1 --name lesson-7-eks
kubectl get nodes
```

## 3. Push the Django image to ECR

Run from the folder with the Django Dockerfile:

```bash
REPO=$(aws ecr describe-repositories --repository-names lesson-5-ecr --region eu-north-1 --query 'repositories[0].repositoryUri' --output text)

aws ecr get-login-password --region eu-north-1 | docker login --username AWS --password-stdin ${REPO%/*}
docker build --platform linux/amd64 -t $REPO:1.0.0 .
docker push $REPO:1.0.0
aws ecr list-images --repository-name lesson-5-ecr --region eu-north-1
```

## 4. Deploy the application

Set `image.repository` in `charts/django-app/values.yaml`, then:

```bash
helm upgrade --install django ./charts/django-app --set-string postgres.passwd='<password>'
kubectl get pods
kubectl get hpa
kubectl get svc django-service   # open EXTERNAL-IP in a browser
```

## 5. Verify

```bash
kubectl get nodes                                  # cluster works: nodes are Ready
helm list                                          # release "django" is deployed
kubectl get deployment,pods,svc,hpa                # HPA: min 2, max 6, CPU 70%
kubectl get configmap django-configmap -o yaml     # environment variables
kubectl exec deploy/django-deployment -- printenv | grep -E "POSTGRES|DEBUG|ALLOWED"   # the app uses them
curl -i http://<EXTERNAL-IP>/                      # the app answers through the LoadBalancer
```

## 6. Clean up

1. `helm uninstall django` (removes the LoadBalancer)
2. Empty `backend.tf`, then run `terraform init -migrate-state`
3. Add `force_destroy = true` to the S3 bucket and `force_delete = true` to the ECR repository, then run `terraform apply`
4. `terraform destroy`
