# Container image for the DeepSeek Harness Web UI (`dsh web`), installed from npm.
# Build from the repository root: docker build -f deploy/docker/Dockerfile -t dsh-web .
# Runtime environment: DEEPSEEK_API_KEY (required for DeepSeek models), PUBLIC_URL
# (browser-facing HTTPS root, for example https://agent.example.com/), and
# optional TRUSTED_HOSTS (space-separated extra authorities).
FROM node:24-bookworm-slim

# Pinned published CLI version; override with --build-arg DSH_VERSION=<version>.
ARG DSH_VERSION=0.2.2-rc.5

# git and ripgrep serve agent tools; xdg-user-dirs reports XDG_DOCUMENTS_DIR,
# where the first-use default Workspace is created; bubblewrap is the preferred Linux sandbox
# runner (Landlock is the fallback when the container forbids user namespaces);
# socat forwards the container port to the loopback-only listener.
RUN apt-get update \
  && apt-get install -y --no-install-recommends bubblewrap ca-certificates git ripgrep socat tini xdg-user-dirs \
  && rm -rf /var/lib/apt/lists/* \
  && npm install -g "@deepseek-ai/dsh@${DSH_VERSION}" \
  && npm cache clean --force

# DSH_HOME keeps settings, credentials, cookie signing keys, and Sessions;
# /workspace is the directory the agent works in. Mount both as volumes.
ENV DSH_HOME=/data/dsh \
    XDG_DOCUMENTS_DIR=/workspace \
    PORT=80
RUN mkdir -p /data/dsh /workspace
VOLUME ["/data", "/workspace"]
WORKDIR /workspace

COPY deploy/docker/entrypoint.sh /usr/local/bin/dsh-entrypoint
RUN chmod 0755 /usr/local/bin/dsh-entrypoint

EXPOSE 80
ENTRYPOINT ["tini", "--", "dsh-entrypoint"]
