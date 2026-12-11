# Chap5 Q2 - Image Docker du projet timesheet : timesheet-guidaramohamedhedi-4ssa6
# Le projet cible Java 8 (pom.xml : java.version 1.8) -> image JRE 8.
# (openjdk:8-jdk-alpine est obsolète sur DockerHub, eclipse-temurin est son remplaçant officiel)
# Construire d'abord le jar : mvn clean package -DskipTests
FROM eclipse-temurin:8-jre-alpine

# Port exposé défini dans src/main/resources/application.properties (server.port=8082)
EXPOSE 8082

COPY target/timesheet-devops-1.0.jar /timesheet-devops.jar

ENTRYPOINT ["java", "-jar", "/timesheet-devops.jar"]
