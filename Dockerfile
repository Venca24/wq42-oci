# --- Phase 1: Build (builder) ---
FROM docker.io/library/rust:1.97.1-slim-trixie AS builder

ARG WQ42_COMMIT=93e5d852

# Install git and dependency libraries for compilation (cargo and rustc is already included)
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    libssl-dev \
    pkg-config \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /build

# Cloning of the repository
RUN git clone https://gitlab.wikimedia.org/toolforge-repos/wq42.git . \
    && git checkout ${WQ42_COMMIT}

# Change the line in src/config.rs with sed
# WQ42 currently (2026-12-17) doesn't support LLM backend configuration through environment variable
RUN sed -i 's|llm-qwen38-27b|custom-model|' src/config.rs
RUN sed -i 's|https://api.wikimedia.org/service/lw/inference/v1/models|http://proxy:8080|' src/config.rs

# Build in release mode
RUN cargo build --release


# --- Phase 2: Runtime ---
FROM docker.io/library/debian:trixie-slim AS runner

LABEL org.opencontainers.image.title="WQ42" \
      org.opencontainers.image.description="Chatbot querying Wikidata in a container using a local LLM" \
      org.opencontainers.image.authors="Václav Zouzalík <Vaclav.Zouzalik@seznam.cz>" \
      org.opencontainers.image.source="https://github.com/Venca24/wq42-oci" \
      org.opencontainers.image.licenses="MIT"

# Install runtime dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    libssl3 \
    && rm -rf /var/lib/apt/lists/*

# Create unprivileged user wq42
RUN useradd --system --no-create-home --shell /bin/false wq42

WORKDIR /app

# Copy compiled binaries, static files and templates from the builder phase
COPY --chown=wq42:wq42 --from=builder /build/target/release/wq42 /app/wq42
COPY --chown=wq42:wq42 --from=builder /build/static /app/static

USER wq42

# Set environment variable and expose the port
ENV OPENROUTER_API_KEY="blablabla"
EXPOSE 8000

CMD ["./wq42"]
