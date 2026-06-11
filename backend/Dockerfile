# ─────────────────────────────────────────────────
# Étape 1 : Build du JAR avec Maven
# ─────────────────────────────────────────────────
FROM maven:3.9-eclipse-temurin-21 AS builder

WORKDIR /app

# Copie uniquement le pom.xml en premier pour profiter du cache Maven
COPY pom.xml .
RUN mvn dependency:go-offline -q

# Copie des sources et build
COPY src ./src
RUN mvn clean package -DskipTests -q

# ─────────────────────────────────────────────────
# Étape 2 : Image finale légère (JRE seulement)
# ─────────────────────────────────────────────────
FROM eclipse-temurin:21-jre-alpine

WORKDIR /app

# Création d'un utilisateur non-root pour la sécurité
RUN addgroup -S locmns && adduser -S locmns -G locmns

# Copie du JAR depuis l'étape de build
COPY --from=builder /app/target/*.jar app.jar

RUN chown locmns:locmns app.jar

USER locmns

EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]
