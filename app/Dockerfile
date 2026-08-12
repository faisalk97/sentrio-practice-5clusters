# ============================================================
# Production Dockerfile for Sentrio Practice Application
# Multi-stage build — small, secure, non-root user
# ============================================================

# Stage 1: Install dependencies
FROM node:20-alpine AS deps
WORKDIR /app
COPY package*.json ./
RUN npm ci --only=production && npm cache clean --force

# Stage 2: Production runner image
FROM node:20-alpine AS runner
WORKDIR /app

# Security: non-root user
RUN addgroup --system --gid 1001 nodejs && \
    adduser --system --uid 1001 appuser

# Copy installed production dependencies
COPY --from=deps /app/node_modules ./node_modules

# Copy application source code
COPY . .

# Set permissions
RUN chown -R appuser:nodejs /app

USER appuser

ENV NODE_ENV=production
ENV PORT=8002

EXPOSE 8002

# ECS container healthcheck
HEALTHCHECK --interval=15s --timeout=5s --start-period=10s --retries=3 \
    CMD node -e "require('http').get('http://localhost:8002/health', (r) => { process.exit(r.statusCode < 400 ? 0 : 1) }).on('error', () => process.exit(1))"

CMD ["node", "index.js"]
