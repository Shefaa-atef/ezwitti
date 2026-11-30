# AI-assisted change: Installs the tested Flutter SDK and web tools alongside Node.js for Codespaces.
FROM node:22-bookworm

RUN apt-get update \
    && apt-get install -y --no-install-recommends git curl unzip xz-utils zip \
    && rm -rf /var/lib/apt/lists/*

ENV PATH="/home/node/flutter/bin:${PATH}"
USER node

RUN git clone --depth 1 --branch 3.41.3 https://github.com/flutter/flutter.git /home/node/flutter \
    && flutter config --no-analytics \
    && flutter precache --web
