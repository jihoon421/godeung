FROM node:22-bookworm-slim AS build
WORKDIR /app

# Docker automatically extracts this local gzip-compressed tar archive.
ADD app.tar.gz /app/

RUN npm ci
RUN npm run build -w @mackerel/shared
RUN npm run typecheck && npm test && npm run build
RUN npm prune --omit=dev

FROM node:22-bookworm-slim AS runtime
WORKDIR /app
ENV NODE_ENV=production

COPY --from=build /app/package.json /app/package-lock.json ./
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/server/package.json ./server/package.json
COPY --from=build /app/server/dist ./server/dist
COPY --from=build /app/shared/package.json ./shared/package.json
COPY --from=build /app/shared/dist ./shared/dist
COPY --from=build /app/client/dist ./client/dist

EXPOSE 3000
CMD ["npm", "start"]
