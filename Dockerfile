# STAGE 1::: Build Stage
FROM node:16-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .
RUN npm run build

# STAGE 2: Production Stage
# We switch to a fresh, tiny image
FROM node:16-alpine AS runner
WORKDIR /app

# We ONLY copy the built files from the 'builder' stage
# This ignores node_modules and source code, saving 90% space!
COPY --from=builder /app/build ./build
COPY --from=builder /app/package*.json ./

# Install only production dependencies (no dev-tools)
RUN npm install --only=production

EXPOSE 3000

# Run the app
CMD ["npm", "start"]
