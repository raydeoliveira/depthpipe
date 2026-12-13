FROM debian:bookworm-slim
ARG DEPTHPIPE_VERSION=0.2.1
ARG DEPTHPIPE_LINUX_SHA256=38a27de0cff4f15198c1a208bf8d9e93953ea43ee86f06998b7c8b4c87261155
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl libcurl4 \
    && curl -fsSL "https://github.com/raydeoliveira/depthpipe/releases/download/v${DEPTHPIPE_VERSION}/depthpipe-${DEPTHPIPE_VERSION}-linux-x86_64.tar.gz" -o /tmp/depthpipe.tar.gz \
    && echo "${DEPTHPIPE_LINUX_SHA256}  /tmp/depthpipe.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/depthpipe.tar.gz -C /tmp \
    && install -m 0755 "/tmp/depthpipe-${DEPTHPIPE_VERSION}-linux-x86_64/depthpipe" /usr/local/bin/depthpipe \
    && rm -rf /tmp/depthpipe.tar.gz "/tmp/depthpipe-${DEPTHPIPE_VERSION}-linux-x86_64" /var/lib/apt/lists/*
USER nobody
ENTRYPOINT ["depthpipe", "mcp"]
