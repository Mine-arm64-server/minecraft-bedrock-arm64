FROM eclipse-temurin:21-jdk-noble
WORKDIR /pnx
RUN apt-get update -qq && \
    apt-get install -y -qq --no-install-recommends ca-certificates curl && \
    rm -rf /var/lib/apt/lists/*
ENTRYPOINT ["java", \
  "-Xms768M", "-Xmx1536M", \
  "-XX:+AlwaysPreTouch", \
  "-XX:+UseG1GC", \
  "-XX:+ParallelRefProcEnabled", \
  "-XX:MaxGCPauseMillis=30", \
  "-XX:+UnlockExperimentalVMOptions", \
  "-XX:+DisableExplicitGC", \
  "-XX:G1NewSizePercent=30", \
  "-XX:G1MaxNewSizePercent=40", \
  "-XX:G1HeapRegionSize=8M", \
  "-XX:G1ReservePercent=20", \
  "-Dfile.encoding=UTF-8", \
  "--add-opens", "java.base/java.lang=ALL-UNNAMED", \
  "--add-opens", "java.base/java.io=ALL-UNNAMED", \
  "--add-opens", "java.base/java.nio=ALL-UNNAMED", \
  "--add-opens", "java.base/sun.nio.ch=ALL-UNNAMED", \
  "-jar", "/pnx/powernukkitx.jar"]
