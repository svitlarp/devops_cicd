## Terraform structure for the infrastructure on AWS 

#### [DEMO video of created AWS recources ](https://youtu.be/tX-mx7Qiyds)

This code creates:
- S3 + DynamoDB: Terraform state storage and locking
- VPC: 3 public and 3 private subnets, Internet Gateway, 3 NAT Gateways
- ECR: repository for the Django Docker image
- EKS: cluster with a managed node group and metrics-server
- Helm chart charts/django-app: Deployment, LoadBalancer Service, ConfigMap, Secret, HPA (2-6 pods, CPU 70%)

To apply:
```
$ terraform init
$ terraform plan
$ terraform apply
```
To clean up:
```
$ terraform destroy
```