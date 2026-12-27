FROM eclipse-temurin:21-jdk-jammy AS build
WORKDIR /build
COPY .mvn .mvn
COPY mvnw pom.xml ./
RUN bash mvnw -B dependency:go-offline
COPY src src
RUN bash mvnw -B package -DskipTests

FROM eclipse-temurin:21-jre-jammy
RUN apt-get update && apt-get install -y --no-install-recommends curl \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --gid 10001 finz && useradd --uid 10001 --gid finz --no-create-home finz
WORKDIR /app
COPY --from=build --chown=finz:finz /build/target/api-*.jar app.jar
USER finz
EXPOSE 8080
ENV SPRING_PROFILES_ACTIVE=postgres
HEALTHCHECK --interval=10s --timeout=5s --start-period=60s --retries=12 \
    CMD curl --fail --silent http://localhost:8080/actuator/health || exit 1
ENTRYPOINT ["java", "-jar", "app.jar"]
