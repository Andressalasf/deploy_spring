# Etapa de build
FROM maven:3.9.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn -q -e -DskipTests dependency:go-offline
COPY . .
RUN mvn -q -DskipTests package

# Etapa de runtime (imagen ligera)
FROM eclipse-temurin:21-jre
ENV JAVA_OPTS="-XX:+UseContainerSupport -XX:MaxRAMPercentage=75.0"
ENV PORT=8080
WORKDIR /app

# Copiamos el jar generado
COPY --from=build /app/target/*.jar /app/app.jar

# Exponer puerto para plataformas PaaS
EXPOSE 8080

# Ejecutar la app (Railway inyecta PORT)
ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -Dserver.port=${PORT} -jar /app/app.jar"]

