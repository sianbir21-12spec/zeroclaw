# Reproducible ZeroClaw build: pin the upstream source revision so a future
# upstream config/schema change cannot silently break this Render deployment.
ARG ZEROCLAW_REF=f21d96aee40984e51a9c6bebc0c28a7622579fe1

FROM rust:slim AS builder
ARG ZEROCLAW_REF

RUN apt-get update && apt-get install -y --no-install-recommends \
    pkg-config libssl-dev git ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
RUN git init . \
    && git remote add origin https://github.com/zeroclaw-labs/zeroclaw.git \
    && git fetch --depth 1 origin "${ZEROCLAW_REF}" \
    && git checkout --detach FETCH_HEAD
RUN cargo build --release --locked

FROM debian:bookworm-slim AS runtime
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -u 65534 zeroclaw || true
WORKDIR /zeroclaw-data

COPY --from=builder /app/target/release/zeroclaw /usr/local/bin/zeroclaw
COPY entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod 0755 /usr/local/bin/entrypoint.sh

ENV HOME=/zeroclaw-data
ENV ZEROCLAW_DATA_DIR=/zeroclaw-data/data

RUN mkdir -p /zeroclaw-data/.zeroclaw /zeroclaw-data/data /zeroclaw-data/workspace \
    && chown -R 65534:65534 /zeroclaw-data

USER 65534:65534
EXPOSE 3000
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["gateway"]
