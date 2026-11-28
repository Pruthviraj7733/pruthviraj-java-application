# Pruthviraj Java Application

A simple Java 21 / Spring Boot application demonstrating an end-to-end DevOps CI/CD pipeline.

## Workflow
GitHub → Jenkins → Maven build and tests → Docker build and tag → Trivy scan → Amazon ECR → Amazon EKS → rollout verification and rollback.

## Run locally
```bash
git clone https://github.com/Pruthviraj7733/pruthviraj-java-application.git
cd pruthviraj-java-application
docker build -t java-application:v1 .
docker run --rm -p 8080:8080 java-application:v1
```
Open http://localhost:8080.

## Endpoints
- / — application home page
- /api/status — JSON status
- /actuator/health — health check
- /actuator/prometheus — Prometheus metrics

## Deployment
See [Setup guide](docs/SETUP.md) for Jenkins, AWS, Kubernetes and monitoring prerequisites. The Jenkinsfile renders the image placeholder in the Kubernetes deployment. The service is internal by default. No AWS credentials are stored in this repository.

## Status
Source and configuration provided for a hands-on lab; live CI/CD and cloud deployment require environment setup and validation.
