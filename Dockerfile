FROM oven/bun:1.3.13 AS build

WORKDIR /app

COPY package.json bun.lock ./
RUN bun install --frozen-lockfile

COPY tsconfig.json ./
COPY src ./src
RUN bun run build

FROM oven/bun:1.3.13 AS runtime

WORKDIR /app

ENV NODE_ENV=production

COPY package.json bun.lock ./
RUN bun install --frozen-lockfile --production

COPY --from=build /app/dist ./dist

EXPOSE 3000 3001

USER bun

ENTRYPOINT ["bun", "dist/cli.js", "server", "--address", "0.0.0.0"]
CMD ["--tunnel-port", "3001"]
