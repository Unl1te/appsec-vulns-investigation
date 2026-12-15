FROM gradle:7.3.1-jdk17 AS builder
COPY --chown=gradle:gradle . /home/gradle/src
WORKDIR /home/gradle/src
RUN gradle --no-daemon dependencyInsight --configuration runtimeClasspath --dependency log4j-core \
    | tee /tmp/log4j-dependency.txt \
    && grep -q 'log4j-core:2.14.1' /tmp/log4j-dependency.txt \
    && gradle --no-daemon clean bootJar

FROM eclipse-temurin:17-jre
WORKDIR /app
COPY --from=builder /home/gradle/src/build/libs/*.jar /app/application.jar
ENV JAVA_TOOL_OPTIONS="-Dcom.sun.jndi.ldap.object.trustURLCodebase=false"
USER 10001:10001
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/application.jar"]
