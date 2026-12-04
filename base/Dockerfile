`# syntax=docker/dockerfile:1@sha256:4edf897a3ffa55b89f906fc8cc78afdb3f1834cc9c7083565e611a8a7d5fe99e
FROM mcr.microsoft.com/devcontainers/base:ubuntu-24.04@sha256:d94c97dd9cacf183d0a6fd12a8e87b526e9e928307674ae9c94139139c0c6eae

ARG TARGETARCH
USER root

# ==============================================================================
# 1. Native Dependencies & APT Repositories (GPG Keys Strictly Pinned by SHA256)
# ==============================================================================
RUN install -m 0755 -d /etc/apt/keyrings \
    # NodeSource Repo (Node 26 LTS)
    && curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key -o /tmp/nodesource.key \
    && echo "b42e0321dabdc24e892115da705cf061167eac12a317f23d329862d0aa0a271d  /tmp/nodesource.key" | sha256sum -c - \
    && gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg /tmp/nodesource.key \
    && rm -f /tmp/nodesource.key \
    && chmod 644 /etc/apt/keyrings/nodesource.gpg \
    && echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_26.x nodistro main" > /etc/apt/sources.list.d/nodesource.list \
    # GitHub CLI Repo
    && curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg -o /tmp/githubcli.gpg \
    && echo "6084d5d7bd8e288441e0e94fc6275570895da18e6751f70f057485dc2d1a811b  /tmp/githubcli.gpg" | sha256sum -c - \
    && install -m 0644 /tmp/githubcli.gpg /usr/share/keyrings/githubcli-archive-keyring.gpg \
    && rm -f /tmp/githubcli.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" > /etc/apt/sources.list.d/github-cli.list \
    # Docker CE CLI Repo
    && curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /tmp/docker.gpg \
    && echo "1500c1f56fa9e26b9b8f42452a553675796ade0807cdce11975eb98170b3a570  /tmp/docker.gpg" | sha256sum -c - \
    && gpg --dearmor -o /etc/apt/keyrings/docker.gpg /tmp/docker.gpg \
    && rm -f /tmp/docker.gpg \
    && chmod 644 /etc/apt/keyrings/docker.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu noble stable" > /etc/apt/sources.list.d/docker.list \
    # Unified APT install
    && apt-get update && apt-get install -y --no-install-recommends \
        acl \
        build-essential \
        ca-certificates \
        curl \
        direnv \
        docker-buildx-plugin \
        docker-ce-cli \
        docker-compose-plugin \
        fd-find \
        gh \
        git \
        gnome-keyring \
        gnupg \
        iproute2 \
        iputils-ping \
        jq \
        net-tools \
        nodejs \
        openssh-client \
        pkg-config \
        postgresql-client \
        python3 \
        redis-tools \
        ripgrep \
        shellcheck \
        socat \
        unzip \
        wget \
        zlib1g \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# ==============================================================================
# 2. npm 12 & Pinned Node Global CLIs (SHA256-Pinned Tarball)
# ==============================================================================
RUN curl -fsSL https://registry.npmjs.org/npm/-/npm-12.2.2.tgz -o /tmp/npm.tgz \
    && echo "07fecbf753e2c3bc10ebeb3e9ed8738f6a0cc1292998b79e2e9f1dd2a5525e0c  /tmp/npm.tgz" | sha256sum -c - \
    && rm -rf /usr/lib/node_modules/npm \
    && mkdir -p /usr/lib/node_modules/npm \
    && tar -xz --strip-components=1 -C /usr/lib/node_modules/npm -f /tmp/npm.tgz \
    && rm -f /tmp/npm.tgz \
    && node /usr/lib/node_modules/npm/bin/npm-cli.js install -g \
        firebase-tools@15.36.0 \
        ui-ux-pro-max-cli@2.15.0 \
    && rm -rf /root/.npm /root/.cache

# ==============================================================================
# 3. Standalone Multi-Arch CLI Binaries (All Strictly Pinned by SHA256)
# ==============================================================================
RUN ARCH="${TARGETARCH:-$(dpkg --print-architecture)}" \
    && case "${ARCH}" in \
      amd64) \
        DOCKER_MCP_ARCH="linux-amd64" \
        DOCKER_MCP_SHA256="e4df4c2dcc013011519da70a546589d8db0c1461a0050070239339675cfca98c" \
        SENTRY_ARCH="x86_64" \
        SENTRY_SHA256="c958865f9d4000183509ea21b1f04925d5390de6d8d87386b9e69f2b305070c3" \
        UV_ARCH="x86_64" \
        UV_SHA256="0bc2e0afabc7791518b20545e54bc5dec8c401b4063ce4b5060133a73210f8ee" \
        SUPA_ARCH="amd64" \
        SUPA_SHA256="bde26c74b368a8f564e931fd2094c1549405ed62e047e42238eb8e38a9fa869c" \
        INF_ARCH="amd64" \
        INF_SHA256="3bd85a0fe9b8dba05ba0b0e4b974d06a95f6c78829185a03097cc209b6b3f638" \
        GLAB_ARCH="amd64" \
        GLAB_SHA256="45d86ac243d76370c5c9e0bcd7766e4fe3096b842a871acf0736d94c8a9a6536" \
        GHMCP_ARCH="x86_64" \
        GHMCP_SHA256="c420926e6a59bf29b18eb80c36f0f48fafb733c3c008bb1d487c294f4d3c6fd7" ;; \
      arm64) \
        DOCKER_MCP_ARCH="linux-arm64" \
        DOCKER_MCP_SHA256="9d833fffb523c290cbd6e69d830a6f525998de0096cddb484ffecd7ce1d3096d" \
        SENTRY_ARCH="aarch64" \
        SENTRY_SHA256="b6e49fca868a36d20da2ada1832a0ce2f9ac7012c128207518b09d6b6c991f4d" \
        UV_ARCH="aarch64" \
        UV_SHA256="33566e9a9736a658745e843cae59e9d749c46b370ec1a96394a1bbae4cfc64bc" \
        SUPA_ARCH="arm64" \
        SUPA_SHA256="d2f9dff3c7f26f90f886df4ea5d9c3db49a9695a4df9a43c3582542c8c5187b8" \
        INF_ARCH="arm64" \
        INF_SHA256="3128721585b42078c9c89513d123c228248fe66bf4fb03ebe171370ce50bb548" \
        GLAB_ARCH="arm64" \
        GLAB_SHA256="00420e2354523f5e587e45ee3b396a545d4cca3ab9f1c04b35b2ef5117c271e9" \
        GHMCP_ARCH="arm64" \
        GHMCP_SHA256="6f79d97406ab6ac5a19f418f25ad5eca2a739f8d651d3b59595cbb90c0b8b648" ;; \
      *) echo "Unsupported architecture: ${ARCH}" && exit 1 ;; \
    esac \
    # docker-mcp CLI plugin v0.44.3
    && mkdir -p /usr/libexec/docker/cli-plugins \
    && curl -fsSL "https://github.com/docker/mcp-gateway/releases/download/v0.44.3/docker-mcp-${DOCKER_MCP_ARCH}.tar.gz" -o /tmp/docker-mcp.tar.gz \
    && echo "${DOCKER_MCP_SHA256}  /tmp/docker-mcp.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/docker-mcp.tar.gz -C /usr/libexec/docker/cli-plugins \
    && rm -f /tmp/docker-mcp.tar.gz \
    && chmod 755 /usr/libexec/docker/cli-plugins/docker-mcp \
    # Sentry CLI v3.8.2
    && curl -fsSL "https://github.com/getsentry/sentry-cli/releases/download/3.8.2/sentry-cli-Linux-${SENTRY_ARCH}" -o /usr/local/bin/sentry \
    && echo "${SENTRY_SHA256}  /usr/local/bin/sentry" | sha256sum -c - \
    && chmod 755 /usr/local/bin/sentry \
    # Astral uv v0.13.12 + pinned redis-mcp-server
    && curl -fsSL "https://github.com/astral-sh/uv/releases/download/0.13.12/uv-${UV_ARCH}-unknown-linux-gnu.tar.gz" -o /tmp/uv.tar.gz \
    && echo "${UV_SHA256}  /tmp/uv.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/uv.tar.gz -C /tmp \
    && install -m 0755 "/tmp/uv-${UV_ARCH}-unknown-linux-gnu/uv" /usr/local/bin/uv \
    && install -m 0755 "/tmp/uv-${UV_ARCH}-unknown-linux-gnu/uvx" /usr/local/bin/uvx \
    && rm -rf /tmp/uv* \
    && env UV_TOOL_DIR="/usr/local/share/uv-tools" UV_TOOL_BIN_DIR="/usr/local/bin" uv tool install --force "redis-mcp-server==0.5.1" \
    # Supabase CLI v3.5.0
    && curl -fsSL "https://github.com/supabase/cli/releases/download/v3.5.0/supabase_3.5.0_linux_${SUPA_ARCH}.tar.gz" -o /tmp/supabase.tar.gz \
    && echo "${SUPA_SHA256}  /tmp/supabase.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/supabase.tar.gz -C /usr/local/bin supabase \
    && rm -f /tmp/supabase.tar.gz \
    && chmod 755 /usr/local/bin/supabase \
    # Infisical CLI v0.45.17
    && curl -fsSL "https://github.com/Infisical/cli/releases/download/v0.45.17/cli_0.45.17_linux_${INF_ARCH}.tar.gz" -o /tmp/infisical.tar.gz \
    && echo "${INF_SHA256}  /tmp/infisical.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/infisical.tar.gz -C /tmp \
    && install -m 0755 /tmp/infisical /usr/local/bin/infisical \
    && rm -rf /tmp/infisical* \
    # GitLab CLI (glab) v1.135.0
    && curl -fsSL "https://gitlab.com/gitlab-org/cli/-/releases/v1.135.0/downloads/glab_1.135.0_linux_${GLAB_ARCH}.tar.gz" -o /tmp/glab.tar.gz \
    && echo "${GLAB_SHA256}  /tmp/glab.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/glab.tar.gz -C /tmp \
    && install -m 0755 /tmp/bin/glab /usr/local/bin/glab \
    && rm -rf /tmp/glab* /tmp/bin \
    # GitHub MCP Server v2.3.0
    && curl -fsSL "https://github.com/github/github-mcp-server/releases/download/v2.3.0/github-mcp-server_Linux_${GHMCP_ARCH}.tar.gz" -o /tmp/github-mcp.tar.gz \
    && echo "${GHMCP_SHA256}  /tmp/github-mcp.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/github-mcp.tar.gz -C /tmp github-mcp-server \
    && install -m 0755 /tmp/github-mcp-server /usr/local/bin/github-mcp-server-bin \
    && rm -f /tmp/github-mcp.tar.gz

# ==============================================================================
# 4. Shared Runtime Environment, Volume Targets & Multi-IDE Extension Links
# ==============================================================================
ENV HOME="/home/vscode"
ENV NODE_OPTIONS="--max-old-space-size=9216"
ENV NPM_CONFIG_UPDATE_NOTIFIER="false"
ENV UV_LINK_MODE="copy"
ENV PATH="$PATH:$HOME/.local/bin"

RUN mkdir -p \
        /home/vscode/.npm \
        /home/vscode/.cache/pip \
        /home/vscode/.cache/uv \
        /home/vscode/.config \
        /home/vscode/.ssh \
        /home/vscode/.vscode-server/extensions \
        /home/vscode/.vscode-server/data/Machine \
        /home/vscode/.antigravity-server/data/Machine \
        /home/vscode/.antigravity-ide-server/data/Machine \
        /home/vscode/.cursor-server/data/Machine \
        /home/vscode/.gemini/config \
        /home/vscode/.gemini/antigravity \
        /home/vscode/.config/Claude \
        /home/vscode/.cursor \
    && ln -sfn /home/vscode/.vscode-server/extensions /home/vscode/.antigravity-server/extensions \
    && ln -sfn /home/vscode/.vscode-server/extensions /home/vscode/.antigravity-ide-server/extensions \
    && ln -sfn /home/vscode/.vscode-server/extensions /home/vscode/.cursor-server/extensions \
    && touch /home/vscode/.sudo_as_admin_successful /home/vscode/.hushlogin \
    && chown -R vscode:vscode /home/vscode

# Shared helper scripts (github-mcp-server wrapper + common workspace init)
COPY --chmod=755 scripts/github-mcp-server.sh /usr/local/bin/github-mcp-server
COPY --chmod=755 scripts/dev-init-common.sh /usr/local/bin/dev-init-common.sh
COPY --chmod=755 scripts/docker-group-entrypoint.sh /usr/local/bin/docker-group-entrypoint.sh
RUN sed -i 's/\r$//' /usr/local/bin/github-mcp-server /usr/local/bin/dev-init-common.sh /usr/local/bin/docker-group-entrypoint.sh

USER vscode
CMD ["sleep", "infinity"]
