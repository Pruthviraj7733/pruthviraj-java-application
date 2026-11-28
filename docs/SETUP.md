# Java application — setup

## Local
Install Java 21, Maven and Docker.
```bash
mvn clean verify
mvn spring-boot:run
# In another terminal:
curl http://localhost:8080/api/status
curl http://localhost:8080/actuator/health
docker build -t java-application:v1 .
docker run --rm -p 8080:8080 java-application:v1
```
Stop the Maven application before running Docker on the same port.

## AWS and Jenkins
Provision an EKS cluster with worker nodes, Metrics Server and ECR repository (enable immutable tags). Configure the Jenkins agent with Java 21, Maven, Docker, AWS CLI v2, kubectl and Trivy. Give its IAM role least-privilege ECR push and EKS describe permissions and grant namespace deployment permissions through EKS access entries/RBAC; namespace creation requires separate cluster permission. Configure a Pipeline from SCM pointing to this repository, Jenkinsfile, and GitHub webhook with a secret. Restrict deployment jobs to trusted main-branch commits. Set AWS_REGION, ECR_REPOSITORY and EKS_CLUSTER parameters. No credentials belong in Git.

```bash
aws ecr create-repository --repository-name java-application --image-tag-mutability IMMUTABLE --region ap-south-1
kubectl -n java-application get deploy,pods,svc,hpa
kubectl -n java-application rollout history deployment/java-application
kubectl -n java-application rollout undo deployment/java-application
```
The pipeline substitutes the image placeholder at deployment time; do not apply the raw deployment manifest unchanged. ClusterIP is internal; configure an authenticated or appropriately secured ingress/ALB for external access. Prometheus can scrape /actuator/prometheus on port 8080; configure your Prometheus discovery and Grafana separately. The pipeline fails on HIGH/CRITICAL image findings; remediate and rebuild. First deployment has no previous revision to roll back to. Infrastructure and monitoring are prerequisites, not provisioned by this repository.
