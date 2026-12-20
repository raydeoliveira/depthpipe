FROM debian:bookworm-slim
ARG DEPTHPIPE_VERSION=0.2.3
ARG DEPTHPIPE_LINUX_SHA256=c8b471f30836f23d07c2a424369edb980f88193acbfe0147a1f08143a5f8d5fc
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl libcurl4 \
    && curl -fsSL "https://github.com/raydeoliveira/depthpipe/releases/download/v${DEPTHPIPE_VERSION}/depthpipe-${DEPTHPIPE_VERSION}-linux-x86_64.tar.gz" -o /tmp/depthpipe.tar.gz \
    && echo "${DEPTHPIPE_LINUX_SHA256}  /tmp/depthpipe.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/depthpipe.tar.gz -C /tmp \
    && install -m 0755 "/tmp/depthpipe-${DEPTHPIPE_VERSION}-linux-x86_64/depthpipe" /usr/local/bin/depthpipe \
    && install -d -m 0755 /usr/local/share/depthpipe/depth-map-example \
    && install -m 0644 "/tmp/depthpipe-${DEPTHPIPE_VERSION}-linux-x86_64/docs/depth-map-example/"* /usr/local/share/depthpipe/depth-map-example/ \
    && rm -rf /tmp/depthpipe.tar.gz "/tmp/depthpipe-${DEPTHPIPE_VERSION}-linux-x86_64" /var/lib/apt/lists/*
WORKDIR /tmp
USER nobody
RUN depthpipe render --fixture depth-map --dry-run --json > /dev/null \
    && depthpipe inspect --fixture spatial --json > /dev/null
ENTRYPOINT ["depthpipe", "mcp"]
