FROM debian:bookworm-slim
ARG DEPTHPIPE_VERSION=0.2.2
ARG DEPTHPIPE_LINUX_SHA256=8b4ab34b58a6a7b5b69a1bb6e8f288f3d0415d562d51cb70703e56057636e3ec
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
