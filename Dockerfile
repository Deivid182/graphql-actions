
FROM node:19-alpine3.15 as base
WORKDIR /app
RUN npm install -g pnpm@12


FROM base as dev-deps
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN pnpm install --frozen-lockfile


FROM base as builder
COPY --from=dev-deps /app/node_modules ./node_modules
COPY . .
# RUN pnpm test
RUN pnpm build

FROM base as prod-deps
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
RUN pnpm install --prod --frozen-lockfile


FROM node:19-alpine3.15 as prod
EXPOSE 3000
WORKDIR /app
ENV APP_VERSION=${APP_VERSION}
COPY --from=prod-deps /app/node_modules ./node_modules
COPY --from=builder /app/dist ./dist

CMD [ "node","dist/main.js"]
