ARG ALPINE_VERSION=3.25
FROM node:22-alpine${ALPINE_VERSION} AS base
WORKDIR /app
ENV npm_config_nodedir=/usr/local
RUN apk add --no-cache python3 make g++
COPY package*.json ./
RUN npm install

FROM base AS build
COPY . .
RUN npm run build:ssr

FROM alpine:${ALPINE_VERSION}
RUN apk add --no-cache ca-certificates libstdc++
COPY --from=build /usr/local/bin/node /usr/local/bin/node
WORKDIR /app
ENV NODE_ENV=production
COPY --from=build /app /app
RUN mkdir -p /app/data
CMD ["node", "src/index.js"]
