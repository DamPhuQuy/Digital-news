FROM maven:3.10.2-eclipse-temurin-17-noble AS build
WORKDIR /build

COPY pom.xml .
RUN mvn --batch-mode --no-transfer-progress dependency:go-offline

COPY src ./src
RUN mvn --batch-mode --no-transfer-progress package

FROM tomcat:10.1.62-jre17-temurin-noble
# Give Tomcat a writable HostConfig directory while keeping its parent configuration root-owned.
RUN chown -R 10001:10001 logs temp webapps work \
    && install -d -m 0750 -o 10001 -g 10001 conf/Catalina/localhost
COPY --from=build /build/target/news.war /usr/local/tomcat/webapps/news.war
USER 10001:10001
