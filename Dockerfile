# Lattice dev container
# Rust 1.100.1 on Debian Bookworm + Node 26 + Tauri Linux dependencies
FROM rust:1.100.1-bookworm

# Install Node 26 via NodeSource
RUN curl -fsSL https://deb.nodesource.com/setup_26.x | bash - \
    && apt-get install -y nodejs=26.15.1-1nodesource1

# Tauri Linux dependencies (WebKit2GTK + build tools)
RUN apt-get update && apt-get install -y --no-install-recommends \
    libwebkit2gtk-4.1-dev \
    libssl-dev \
    libgtk-3-dev \
    libayatana-appindicator3-dev \
    librsvg2-dev \
    patchelf \
    libxdo-dev \
    libxcb-shape0-dev \
    libxcb-xfixes0-dev \
    curl \
    wget \
    file \
    pkg-config \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# Install Tauri CLI
RUN cargo install tauri-cli --version 2.13.1 --locked
RUN cargo install wasm-pack --version 0.15.2 --locked

# Install cargo tools
RUN rustup component add rustfmt clippy

WORKDIR /workspace

# Pre-cache dependencies by copying manifests first
COPY Cargo.toml Cargo.lock* ./
COPY crates/ crates/
COPY src-tauri/ src-tauri/
COPY tests/ tests/
RUN cargo fetch

CMD ["bash"]
