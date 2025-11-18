# ==========================================
# Multi-Stage Build for AI Tutor API
# ==========================================

# ==========================================
# Stage 1: Dependencies
# ==========================================
FROM node:22-alpine AS dependencies

LABEL stage=dependencies
LABEL description="Install production dependencies"

RUN apk add --no-cache dumb-init

WORKDIR /app

COPY package*.json ./

RUN npm install --omit=dev --production && \
    npm cache clean --force

# ==========================================
# Stage 2: Build
# ==========================================
FROM node:22-alpine AS build

LABEL stage=build
LABEL description="Compile TypeScript to JavaScript with esbuild"

WORKDIR /app

COPY package*.json ./
COPY tsconfig.json ./
COPY build.mjs ./

RUN npm install

COPY src/ ./src/

# Build with esbuild
RUN npm run build && \
    ls -la dist/ && \
    echo "Build completed successfully"

# ==========================================
# Stage 3: Production
# ==========================================
FROM node:22-alpine AS production

LABEL maintainer="your-email@example.com"
LABEL description="AI Tutor API with Redis caching and chat memory"
LABEL version="1.0.0"

ENV NODE_ENV=production \
    PORT=3000 \
    LOG_LEVEL=info \
    NODE_OPTIONS="--max-old-space-size=1536 --enable-source-maps" \
    AWS_NODEJS_CONNECTION_REUSE_ENABLED=1 \
    AWS_SDK_LOAD_CONFIG=1

WORKDIR /app

RUN apk add --no-cache \
    dumb-init \
    curl \
    ca-certificates && \
    rm -rf /var/cache/apk/* /tmp/*

COPY --from=dependencies --chown=node:node /app/node_modules ./node_modules
COPY --from=build --chown=node:node /app/dist ./dist
COPY --chown=node:node package*.json ./

RUN mkdir -p /app/logs && \
    chown -R node:node /app

USER node

EXPOSE 3000

HEALTHCHECK --interval=30s \
    --timeout=5s \
    --start-period=60s \
    --retries=3 \
    CMD curl -f http://localhost:3000/health || exit 1

ENTRYPOINT ["dumb-init", "--"]

CMD ["node", "--enable-source-maps", "dist/server.js"]
