
# 1. Base image with Java 17
FROM eclipse-temurin:17-jre-jammy

# 2. JMeter version
ARG JMETER_VERSION=5.6.3

# 3. JMeter environment
ENV JMETER_HOME=/opt/jmeter
ENV PATH="${JMETER_HOME}/bin:${PATH}"

# 4. Install required Linux utilities
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    curl \
    ca-certificates \
    tar && \
    rm -rf /var/lib/apt/lists/*

# 5. Download and install Apache JMeter
RUN curl -fsSL \
    https://archive.apache.org/dist/jmeter/binaries/apache-jmeter-${JMETER_VERSION}.tgz \
    -o /tmp/jmeter.tgz && \
    mkdir -p /opt && \
    tar -xzf /tmp/jmeter.tgz -C /opt && \
    ln -s /opt/apache-jmeter-${JMETER_VERSION} ${JMETER_HOME} && \
    rm /tmp/jmeter.tgz

# 6. Install Dummy Sampler plugin and its dependency
RUN curl -fsSL \
    https://repo.maven.apache.org/maven2/kg/apc/jmeter-plugins-dummy/0.4/jmeter-plugins-dummy-0.4.jar \
    -o ${JMETER_HOME}/lib/ext/jmeter-plugins-dummy-0.4.jar && \
    curl -fsSL \
    https://repo.maven.apache.org/maven2/kg/apc/jmeter-plugins-cmn-jmeter/0.7/jmeter-plugins-cmn-jmeter-0.7.jar \
    -o ${JMETER_HOME}/lib/ext/jmeter-plugins-cmn-jmeter-0.7.jar

# 7. Create a non-root user
RUN useradd --create-home --uid 10001 --shell /usr/sbin/nologin jmeter && \
    mkdir -p /results && \
    chown -R jmeter:jmeter /results

# 8. Copy JMX project files
WORKDIR /test
COPY --chown=jmeter:jmeter . /test/

# 9. Run as non-root user
USER jmeter

# 10. Default JMeter execution
ENTRYPOINT ["jmeter"]

CMD ["-n", "-t", "/test/Dummy_Script.jmx", \
     "-l", "/results/results.jtl", \
     "-j", "/results/jmeter.log", \
     "-e", "-o", "/results/html-report"]
