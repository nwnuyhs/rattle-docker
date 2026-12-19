# Unofficial Docker image of the Rattle compiler (anthropics/rattle), x86-64 Linux.
#
# The toolchain is rattleup's prebuilt build (github.com/mikamika06/rattleup) of
# anthropics/rattle 3237c1496. Both the archive and bin/rattle are checked against
# pinned SHA-256s; the compiler's hash is the one independent bootstraps report in
# anthropics/rattle#13, since Rattle's bootstrap is reproducible.
#
#   slim (default): compiler + prebuilt standard library, for `rattle-run` (unproved builds)
#   full:           the whole toolchain, which also supports `rattle-run --proved`

ARG RELEASE=rattle-3237c1496
ARG ARCHIVE_SHA256=71fce15c5c67b74e81a5236d9e5d1a3018adb6ad7244cd82bafa6cd810b3d78f
ARG COMPILER_SHA256=f33002fbf311d44a0c1d4df229dbcbed5bdb06e401a992fb12f615fdc35747e0

FROM debian:bookworm-slim AS fetch
ARG RELEASE ARCHIVE_SHA256 COMPILER_SHA256
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl zstd \
    && rm -rf /var/lib/apt/lists/*
RUN curl -fsSL --retry 3 -o /tmp/rattle.tar.zst \
      "https://github.com/mikamika06/rattleup/releases/download/${RELEASE}/rattle-x86_64-linux.tar.zst" \
    && echo "${ARCHIVE_SHA256}  /tmp/rattle.tar.zst" | sha256sum -c - \
    && zstd -dc /tmp/rattle.tar.zst | tar -xf - -C /opt \
    && rm /tmp/rattle.tar.zst \
    && mv /opt/rattle-x86_64-linux /opt/rattle \
    && echo "${COMPILER_SHA256}  /opt/rattle/bin/rattle" | sha256sum -c - \
    && (cd /opt/rattle && sha256sum --quiet -c SHA256SUMS)
# The slim tree: what an unproved build reads.
RUN set -e; B=bazel-out/k8-fastbuild/bin; cd /opt/rattle; mkdir -p /slim/toolchain; \
    cp -a bin lib examples notices LICENSE NOTICE UPSTREAM_COMMIT BUILD-INFO /slim/; \
    cp -a toolchain/steps /slim/toolchain/; \
    for c in core os access heap global alloc std; do \
      mkdir -p "/slim/toolchain/root/$B/library/$c"; \
      cp -a "toolchain/root/$B/library/$c/$c".rt? "/slim/toolchain/root/$B/library/$c/"; \
    done

FROM debian:bookworm-slim AS base
LABEL org.opencontainers.image.title="rattle" \
      org.opencontainers.image.description="Unofficial Docker image of the Rattle compiler (Anthropic's verified, Rust-like language). Not affiliated with Anthropic." \
      org.opencontainers.image.source="https://github.com/nwnuyhs/rattle-docker" \
      org.opencontainers.image.licenses="Apache-2.0"
ENV RATTLE_HOME=/opt/rattle PATH=/opt/rattle/bin:$PATH
WORKDIR /src

FROM base AS full
COPY --from=fetch /opt/rattle /opt/rattle
RUN [ "$(rattle-run /opt/rattle/examples/hello.rt)" = hello ] \
    && [ "$(rattle-run --proved /opt/rattle/examples/hello.rt)" = hello ] \
    && rm -rf /root/.cache
CMD ["rattle-run", "--help"]

FROM base AS slim
COPY --from=fetch /slim /opt/rattle
RUN printf 'fn main() {\n    println!("Hello from Rattle!");\n}\n' > /tmp/hello.rs \
    && [ "$(rattle-run --release /tmp/hello.rs)" = "Hello from Rattle!" ] \
    && rm -rf /tmp/hello.rs /root/.cache
CMD ["rattle-run", "--help"]
