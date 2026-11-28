# Pruthviraj Java Application

Simple JSP application packaged as a WAR using Java 21 and Apache Tomcat 10.1.

## CI/CD
GitHub → Jenkins → Docker multi-stage build (WAR packaging) → HTTP smoke tests → Trivy → ECR → EKS → rollout verification and rollback.

## Local run
```bash
docker build -t java-application:v1 .
docker run --rm -p 8080:8080 java-application:v1
```
Open http://localhost:8080/java-application/

Health: /java-application/health.jsp
Readiness: /java-application/ready.jsp

See [setup guide](docs/SETUP.md). No Maven required. Prometheus application metrics are not included in this JSP version. Live build and deployment require validation.
