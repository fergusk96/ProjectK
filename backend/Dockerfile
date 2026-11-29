# syntax=docker/dockerfile:1

# ---- Build stage: compile and package a runnable fat jar ----
FROM eclipse-temurin:25-jdk AS build
WORKDIR /workspace

# Optional extra CA certificates (e.g. a corporate TLS-inspection root such as
# Zscaler) so Gradle can download dependencies. Drop *.crt (PEM) files into
# backend/docker/certs/ - that folder's contents are git-ignored.
COPY docker/certs/ /tmp/extra-certs/
RUN for f in /tmp/extra-certs/*.crt; do \
      [ -e "$f" ] || continue; \
      keytool -importcert -noprompt -cacerts -storepass changeit \
        -alias "extra-$(basename "$f" .crt)" -file "$f"; \
    done

# Download Gradle and dependencies first so they are cached between builds.
COPY gradlew settings.gradle.kts build.gradle.kts gradle.properties ./
COPY gradle/ gradle/
RUN --mount=type=cache,target=/root/.gradle \
    ./gradlew --no-daemon dependencies > /dev/null

COPY src/ src/
RUN --mount=type=cache,target=/root/.gradle \
    ./gradlew --no-daemon shadowJar -x test \
 && cp build/libs/*-all.jar /workspace/app.jar

# ---- Runtime stage: slim JRE image ----
FROM eclipse-temurin:25-jre
RUN useradd --system --uid 10001 app
WORKDIR /app
COPY --from=build /workspace/app.jar app.jar
USER app
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
