FROM maven:3.9-eclipse-temurin-25-alpine AS builder
WORKDIR /build
COPY pom.xml ./
COPY src src
RUN --mount=type=cache,target=/root/.m2 mvn package -Dmaven.test.skip=true -T 1C -B -ntp && \
    java -Djarmode=tools -jar target/*.jar extract --layers --launcher --destination /build/extracted && \
    mkdir -p /build/extracted/snapshot-dependencies
FROM eclipse-temurin:25-jre-alpine
WORKDIR /app
RUN apk add --no-cache --repository=https://dl-cdn.alpinelinux.org/alpine/edge/main postgresql19-client
COPY --from=builder /build/extracted/dependencies/ ./
COPY --from=builder /build/extracted/spring-boot-loader/ ./
COPY --from=builder /build/extracted/snapshot-dependencies/ ./
COPY --from=builder /build/extracted/application/ ./
RUN mkdir -p /var/app/storage/news /var/app/storage/recruitments /var/app/storage/contacts /var/app/storage/resumes /var/app/storage/media /var/app/storage/backups
ENV JAVA_OPTS="-Xms256m -Xmx448m -XX:+UseG1GC -XX:MaxMetaspaceSize=128m -XX:+ExitOnOutOfMemoryError"
EXPOSE 8080
ENTRYPOINT ["/bin/sh", "-c", "mkdir -p /var/app/storage/news /var/app/storage/recruitments /var/app/storage/contacts /var/app/storage/resumes /var/app/storage/media /var/app/storage/backups && exec java $JAVA_OPTS org.springframework.boot.loader.launch.JarLauncher"]