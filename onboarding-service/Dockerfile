# Use lightweight Java 21 image
FROM eclipse-temurin:21-jdk-alpine

# Set working directory
WORKDIR /app

# Copy built jar into container
COPY target/*.jar app.jar

# Expose service port
EXPOSE 8081

# Run application
ENTRYPOINT ["java","-jar","/app/app.jar"]
