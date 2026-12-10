# gfs-xpress.com: static Astro build served by nginx.
#
#   docker build -t gfs-xpress-web \
#     --build-arg PUBLIC_QUOTE_ENDPOINT=https://... \
#     --build-arg PUBLIC_CONTACT_ENDPOINT=https://... .
#   docker run -d --name gfs-xpress-web --restart unless-stopped -p 127.0.0.1:3047:80 gfs-xpress-web
#
# PUBLIC_* values are baked into the HTML at build time (see .env.example);
# changing one needs a rebuild. Empty = that form stays in preview mode.

FROM node:24-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY . .

ARG PUBLIC_QUOTE_ENDPOINT=""
ARG PUBLIC_CARRIER_ENDPOINT=""
ARG PUBLIC_PORTAL_ENDPOINT=""
ARG PUBLIC_CONTACT_ENDPOINT=""
ARG PUBLIC_TRACK_URL=""
ARG PUBLIC_PORTAL_URL=""
ARG PUBLIC_CANONICAL_ORIGIN=""
ARG PUBLIC_NOINDEX=""
ENV PUBLIC_QUOTE_ENDPOINT=$PUBLIC_QUOTE_ENDPOINT \
    PUBLIC_CARRIER_ENDPOINT=$PUBLIC_CARRIER_ENDPOINT \
    PUBLIC_PORTAL_ENDPOINT=$PUBLIC_PORTAL_ENDPOINT \
    PUBLIC_CONTACT_ENDPOINT=$PUBLIC_CONTACT_ENDPOINT \
    PUBLIC_TRACK_URL=$PUBLIC_TRACK_URL \
    PUBLIC_PORTAL_URL=$PUBLIC_PORTAL_URL \
    PUBLIC_CANONICAL_ORIGIN=$PUBLIC_CANONICAL_ORIGIN \
    PUBLIC_NOINDEX=$PUBLIC_NOINDEX
RUN npm run build

FROM nginx:1.27-alpine
COPY deploy/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 80
