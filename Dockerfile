FROM node:22.24.0-bookworm-slim@sha256:bb1bfa8eeb0ecbb463fc52f1b689d147b73f53cc57ab6cf0d22eb27504e27070
# bookworm-security fixes (libpam, libzstd, ...) reach the base image weeks late; pull them whenever this layer rebuilds (base bump or no-cache build)
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get upgrade -y -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold && rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*
WORKDIR /app
COPY package.json package-lock.json ./
RUN --mount=type=cache,target=/root/.npm npm ci
# The runtime only runs node; the npm bundled with node 22 carries CVEs Renovate can't bump, so drop it
RUN rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx
COPY . .
ENV NODE_ENV=production
CMD ["node", "./bin/www"]
