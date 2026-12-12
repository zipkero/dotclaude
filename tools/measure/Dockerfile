FROM node:22-bookworm
ARG CLAUDE_VERSION=latest
ARG GO_VERSION=1.27.5
RUN apt-get update && apt-get install -y --no-install-recommends git jq ripgrep && rm -rf /var/lib/apt/lists/*
RUN curl -fsSL "https://go.dev/dl/go${GO_VERSION}.linux-$(dpkg --print-architecture).tar.gz" | tar -C /usr/local -xz
ENV PATH=/usr/local/go/bin:$PATH GOTOOLCHAIN=local
RUN curl -fsSL https://dot.net/v1/dotnet-install.sh | bash -s -- --channel 8.0 --install-dir /usr/share/dotnet && ln -s /usr/share/dotnet/dotnet /usr/local/bin/dotnet
ENV DOTNET_CLI_TELEMETRY_OPTOUT=1 DOTNET_NOLOGO=1
RUN npm install -g @anthropic-ai/claude-code@${CLAUDE_VERSION}
USER node
WORKDIR /work
RUN git config --global user.name measure && git config --global user.email measure@example.invalid && git config --global --add safe.directory '*'
