FROM johly/airtrail:v3.16.0

COPY prepare.mjs /app/ha/prepare.mjs
COPY --chmod=755 run.sh /app/ha/run.sh

ENTRYPOINT ["/app/ha/run.sh"]

LABEL \
    org.opencontainers.image.title="AirTrail (Home Assistant)" \
    org.opencontainers.image.source="https://github.com/pawerak/ha-apps" \
    org.opencontainers.image.licenses="GPL-3.0"
