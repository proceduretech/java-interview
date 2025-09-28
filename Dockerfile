# Multi-stage Dockerfile with test stage

# Base stage with common dependencies
FROM eclipse-temurin:21-jdk-alpine AS base
WORKDIR /app
RUN apk add --no-cache maven
COPY pom.xml .

# Download dependencies (cached layer)
RUN mvn dependency:go-offline -B

# Copy source code
COPY src ./src

# Test stage - runs tests in isolated environment
FROM base AS test
RUN mvn clean test

# Build stage - creates the application jar
FROM base AS build
RUN mvn clean package -DskipTests

# Production stage - minimal runtime image
FROM eclipse-temurin:21-jre-alpine AS production
WORKDIR /app
COPY --from=build /app/target/demo-0.0.1-SNAPSHOT.jar app.jar
EXPOSE 8080
CMD ["java", "-jar", "app.jar"]

# Default target is production
FROM production