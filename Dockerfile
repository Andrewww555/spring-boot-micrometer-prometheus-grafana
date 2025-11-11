# ---------- Build stage ----------
FROM maven:3.9.6-eclipse-temurin-17 AS build
WORKDIR /app

# Копируем исходники модуля Spring Boot (ваш проект лежит в demo/demo)
COPY demo/demo/pom.xml ./
COPY demo/demo ./

# Собираем jar без тестов
RUN mvn -q -DskipTests package

# ---------- Runtime stage ----------
FROM eclipse-temurin:17-jre-alpine
WORKDIR /

VOLUME /tmp

# Копируем собранный jar из предыдущего слоя
COPY --from=build /app/target/*.jar /app.jar

EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app.jar"]