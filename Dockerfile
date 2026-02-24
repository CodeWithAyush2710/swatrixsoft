# ========================
# Stage 1: Install dependencies
# ========================
FROM node:20-alpine AS deps
WORKDIR /app

# libc6-compat needed for native modules (bcryptjs, mongoose, etc.) on Alpine
RUN apk add --no-cache libc6-compat

COPY package.json package-lock.json* ./
RUN npm ci --legacy-peer-deps

# ========================
# Stage 2: Build the app
# ========================
FROM node:20-alpine AS builder
WORKDIR /app

COPY --from=deps /app/node_modules ./node_modules
COPY . .

# Tell Next.js not to collect telemetry during build
ENV NEXT_TELEMETRY_DISABLED=1
ENV NODE_ENV=production

# Build args for env vars that must be baked in at build time (NEXT_PUBLIC_*)
# Uncomment when Paytm env vars are ready:
# ARG NEXT_PUBLIC_PAYTM_MID
# ARG NEXT_PUBLIC_PAYTM_WEBSITE
# ARG NEXT_PUBLIC_PAYTM_ENV

# ENV NEXT_PUBLIC_PAYTM_MID=$NEXT_PUBLIC_PAYTM_MID
# ENV NEXT_PUBLIC_PAYTM_WEBSITE=$NEXT_PUBLIC_PAYTM_WEBSITE
# ENV NEXT_PUBLIC_PAYTM_ENV=$NEXT_PUBLIC_PAYTM_ENV

RUN npm run build

# ========================
# Stage 3: Production runner
# ========================
FROM node:20-alpine AS runner
WORKDIR /app

RUN apk add --no-cache libc6-compat

ENV NODE_ENV=production
ENV NEXT_TELEMETRY_DISABLED=1

# Non-root user for security
RUN addgroup --system --gid 1001 nodejs && \
    adduser  --system --uid 1001 nextjs

# Copy built standalone server
COPY --from=builder --chown=nextjs:nodejs /app/public          ./public
COPY --from=builder --chown=nextjs:nodejs /app/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/.next/static    ./.next/static

USER nextjs

EXPOSE 3000
ENV PORT=3000
ENV HOSTNAME="0.0.0.0"

# next build --standalone produces server.js at the root
CMD ["node", "server.js"]
