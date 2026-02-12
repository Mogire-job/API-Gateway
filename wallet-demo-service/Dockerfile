# Use lightweight Java 21 image
FROM eclipse-temurin:21-jdk-alpine

# Set working directory
WORKDIR /app

# Copy the built jar into the container (now in the same folder as Dockerfile)
COPY wallet-demo-service-1.0.0.jar app.jar

# Expose service port
EXPOSE 8070

# Run application
ENTRYPOINT ["java","-jar","/app/app.jar"]
