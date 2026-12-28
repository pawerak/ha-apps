FROM node:22-alpine

ENV NODE_ENV=production
WORKDIR /app

COPY package.json package-lock.json ./
# better-sqlite3 ships ready binaries for Alpine, so nothing has to be compiled.
RUN npm ci --omit=dev --ignore-scripts && npm cache clean --force

COPY run.sh summary.mjs report.mjs ./
RUN chmod 755 run.sh

CMD ["/app/run.sh"]

LABEL \
    org.opencontainers.image.title="Actual Card Spending (Home Assistant)" \
    org.opencontainers.image.source="https://github.com/pawerak/ha-apps"
