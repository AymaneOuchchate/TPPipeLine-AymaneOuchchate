ARG MAVEN_IMAGE=maven:3.9-eclipse-temurin-17
ARG JAVA_IMAGE=eclipse-temurin:17-jre
FROM ${MAVEN_IMAGE} AS build
USER root
WORKDIR /app
COPY pom.xml .
COPY src/ src/
RUN mvn -B -Dmaven.repo.local=/app/.m2 verify && \
    cp /app/.m2/org/postgresql/postgresql/42.7.14/postgresql-42.7.14.jar /app/postgresql.jar

FROM ${JAVA_IMAGE}
WORKDIR /app
COPY --from=build /app/target/tp-docker-compose-1.0.0.jar /app/app.jar
COPY --from=build /app/postgresql.jar /app/postgresql.jar
USER 10001:10001
EXPOSE 8080
ENTRYPOINT ["java", "-cp", "/app/app.jar:/app/postgresql.jar", "ma.emsi.App"]
