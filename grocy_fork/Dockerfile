ARG BUILD_FROM=ghcr.io/hassio-addons/base:21.1.1
# hadolint ignore=DL3006
FROM ${BUILD_FROM}

# Get composer
# hadolint ignore=DL3022
COPY --from=composer:2 /usr/bin/composer /usr/local/bin/composer

# Set shell
SHELL ["/bin/bash", "-o", "pipefail", "-c"]

# Patches applied to the Grocy source during the build, so a Grocy update that
# no longer matches them fails the build instead of the add-on at runtime.
COPY patches /patches

# Setup base
# Built from the Drigster/grocy fork instead of a Grocy release
ARG GROCY_REPOSITORY="https://github.com/Drigster/grocy.git"
ARG GROCY_VERSION="parent-products/8-disallow-direct-consume"
# hadolint ignore=DL3003
RUN \
    apk add --no-cache \
        nginx \
        php85-ctype \
        php85-exif \
        php85-fileinfo \
        php85-fpm \
        php85-gd \
        php85-iconv \
        php85-intl \
        php85-ldap \
        php85-mbstring \
        php85-pdo_sqlite \
        php85-pdo \
        php85-simplexml \
        php85-tokenizer \
        php85-openssl \
        php85 \
    \
    # SQLite 3.54.x (Alpine 3.24) fails with "VIEWs and/or subqueries nested
    # too deep" on any product change (grocy/grocy#3010), fixed in 3.55.0
    && apk add --no-cache \
        --repository=https://dl-cdn.alpinelinux.org/alpine/edge/main \
        "sqlite-libs>=3.55.0" \
    \
    && apk add --no-cache --virtual .build-dependencies \
        git \
        nodejs \
        npm \
        patch \
        php85-phar \
    \
    && git clone --branch "${GROCY_VERSION}" --depth=1 \
        "${GROCY_REPOSITORY}" /var/www/grocy \
    \
    && cd /var/www/grocy \
    \
    && patch -p1 < /patches/fix_braindamage.patch \
    && patch -p1 < /patches/fix_viewcache_isolation.patch \
    \
    && php85 /usr/local/bin/composer install --no-dev \
    && npm install \
        --no-audit \
        --no-fund \
        --no-update-notifier \
        --omit=dev \
    \
    && mv /var/www/grocy/node_modules /var/www/grocy/public/packages \
    && npm cache clean --force \
    && apk del --no-cache --purge .build-dependencies \
    \
    && find /var/www/ -type f -name "*.md" -depth -exec rm -f {} \; \
    && rm -f -r \
        /etc/nginx \
        /etc/php85/php-fpm.d/www.conf \
        /patches \
        /root/.composer \
        /root/.npm \
        /tmp/* \
        /usr/local/bin/composer \
        /var/www/grocy/.git \
        /var/www/grocy/.tx \
        /var/www/grocy/.vscode \
        /var/www/grocy/build_tools \
        /var/www/grocy/build.bat

# Copy root filesystem
COPY rootfs /

# Build arguments
ARG BUILD_ARCH
ARG BUILD_DATE
ARG BUILD_DESCRIPTION
ARG BUILD_NAME
ARG BUILD_REF
ARG BUILD_REPOSITORY
ARG BUILD_VERSION

# Labels
LABEL \
    io.hass.name="${BUILD_NAME}" \
    io.hass.description="${BUILD_DESCRIPTION}" \
    io.hass.arch="${BUILD_ARCH}" \
    io.hass.type="addon" \
    io.hass.version=${BUILD_VERSION} \
    maintainer="Franck Nijhof <opensource@frenck.dev>" \
    org.opencontainers.image.title="${BUILD_NAME}" \
    org.opencontainers.image.description="${BUILD_DESCRIPTION}" \
    org.opencontainers.image.vendor="Home Assistant Community Apps" \
    org.opencontainers.image.authors="Franck Nijhof <opensource@frenck.dev>" \
    org.opencontainers.image.licenses="MIT" \
    org.opencontainers.image.url="https://frenck.dev/home-assistant-apps" \
    org.opencontainers.image.source="https://github.com/${BUILD_REPOSITORY}" \
    org.opencontainers.image.documentation="https://github.com/${BUILD_REPOSITORY}/blob/main/README.md" \
    org.opencontainers.image.created=${BUILD_DATE} \
    org.opencontainers.image.revision=${BUILD_REF} \
    org.opencontainers.image.version=${BUILD_VERSION}
