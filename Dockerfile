# --- Phase 1: Build (builder) ---
FROM docker.io/library/rust:1.97.1-slim-trixie AS builder

ARG WQ42_COMMIT=0873966d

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
RUN sed -i 's|https://openrouter.ai/api/v1|http://llama-cpp-server:8080/v1|' src/config.rs

# Build in release mode
RUN cargo build --release


# --- Phase 2: Runtime ---
FROM docker.io/library/debian:trixie-slim AS runner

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
COPY --chown=wq42:wq42 --from=builder /build/templates /app/templates

USER wq42

# Set environment variable and expose the port
ENV OPENROUTER_API_KEY=""
EXPOSE 8000

CMD ["./wq42"]
