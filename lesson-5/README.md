## Terraform structure for the infrastructure on AWS 

#### [DEMO video of creating AWS recources ](https://youtu.be/VfFXVMQiF-g)
#### [DEMO video of created AWS recources ](https://youtu.be/F4WBQ0TyA6Q)


This code creates:
- S3 + DynamoDB: Terraform state storage and locking
- VPC: 3 public and 3 private subnets, Internet Gateway, 3 NAT Gateways
- ECR: repository for the Django Docker image
- EKS: cluster with a managed node group and metrics-server
- Helm chart charts/django-app: Deployment, LoadBalancer Service, ConfigMap, Secret, HPA (2-6 pods, CPU 70%)


### About PostgreSQL Credentials Configuration
Since the Django application uses a PostgreSQL database, the database connection credentials are configured in the Helm chart's **values.yaml** file for deployment to AWS EKS.
The PostgreSQL password  is configured separately from the default Helm values in the **values-secret.yaml** file. 
Before installing the Helm chart, you must provide the PostgreSQL password in the following format:

postgres: \
&nbsp;&nbsp;passwd: "your-postgres-passwd"

The password is wrapped by Helm's **required** function in templates/secret.yaml. If the password is missing or empty, Helm stops template rendering and displays an error message. The values-secret.yaml file must be explicitly provided using the -f flag as:

```
helm install django-app ./charts/django-app -f ./charts/django-app/values-secret.yaml
```
However, PostgreSQL is not currently deployed as part of the Helm chart, while POSTGRES_HOST is set to postgres; therefore, pages that require database access may not be available.

## 1. Create infrastructure
To apply:
```
$ terraform init
$ terraform plan
$ terraform apply
```

On the first run the S3 bucket does not exist yet, so `backend.tf` empty.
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
kubectl get nodes                                 
helm list                                         
kubectl get deployment,pods,svc,hpa                # HPA: min 2, max 6, CPU 70%
kubectl get configmap django-configmap -o yaml    
curl -i http://<EXTERNAL-IP>/                      # the app answers through the LoadBalancer
```

## 6. Clean up

`helm uninstall django` (removes the LoadBalancer)
Empty `backend.tf`, then run `terraform init -migrate-state`
Add `force_destroy = true` to the S3 bucket and `force_delete = true` to the ECR repository, then run `terraform apply`
```
$ terraform destroy
```