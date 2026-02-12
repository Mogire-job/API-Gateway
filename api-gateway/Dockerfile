# Use lightweight Java 21 image
FROM eclipse-temurin:21-jdk-alpine

WORKDIR /app

# Copy JAR from same folder as Dockerfile
COPY api-gateway-0.0.1-SNAPSHOT.jar app.jar

# Expose service port
EXPOSE 8080

# Run application
ENTRYPOINT ["java","-jar","/app/app.jar"]
