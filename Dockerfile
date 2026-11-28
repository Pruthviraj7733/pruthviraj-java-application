# Stage 1: Build
FROM tomcat:10.1-jdk21-temurin AS my-build

WORKDIR /opt/myapp

COPY src/ .

RUN jar -cvf java-application.war \
    index.jsp health.jsp ready.jsp WEB-INF/


# Stage 2: Runtime
FROM tomcat:10.1-jre21-temurin-noble

LABEL org.opencontainers.image.title="PayCore"
LABEL org.opencontainers.image.version="1.0.0"
LABEL org.opencontainers.image.description="Payment Operations Portal"

RUN groupadd --gid 10001 appgroup && \
    useradd --uid 10001 --gid 10001 \
    --no-create-home --shell /usr/sbin/nologin appuser && \
    rm -rf /usr/local/tomcat/webapps/* && \
    chown -R 10001:10001 /usr/local/tomcat

COPY --from=my-build --chown=10001:10001 \
    /opt/myapp/java-application.war \
    /usr/local/tomcat/webapps/java-application.war

ENV JAVA_OPTS="-Xms64m -Xmx256m -XX:+ExitOnOutOfMemoryError"

USER 10001:10001

EXPOSE 8080

CMD ["catalina.sh", "run"]
