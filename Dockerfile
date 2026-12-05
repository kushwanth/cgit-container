FROM alpine:3.24.4 AS builder

ARG CGIT_VERSION=1.3.1

RUN apk add --no-cache \
    autoconf ca-certificates curl gcc git libzip-dev \
    linux-headers lua5.4-dev make musl-dev openssl-dev perl zlib-dev

WORKDIR /src
RUN curl -fsSL "https://git.zx2c4.com/cgit/snapshot/cgit-${CGIT_VERSION}.tar.xz" | tar xJ
WORKDIR /src/cgit-${CGIT_VERSION}
RUN make get-git

RUN cat > cgit.conf <<'EOF'
CGIT_SCRIPT_PATH = /usr/share/webapps/cgit
CGIT_DATA_PATH = /usr/share/webapps/cgit
CGIT_CONFIG = /etc/cgitrc
CACHE_ROOT = /var/cache/cgit
prefix = /usr
LUA_PKGCONFIG = lua5.4
NO_REGEX = NeedsStartEnd
NO_GETTEXT = YesPlease
EOF

RUN make -j"$(nproc)" NO_REGEX=NeedsStartEnd NO_GETTEXT=YesPlease \
    && make install DESTDIR=/build-output NO_REGEX=NeedsStartEnd NO_GETTEXT=YesPlease

FROM nginx:stable-alpine

ARG CGIT_VERSION=1.3.1
ENV CGIT_VERSION=${CGIT_VERSION}

ENV CGIT_TITLE="CGit" \
    CGIT_DESC="The hyperfast web frontend for Git repositories" \
    CGIT_WORKERS=1 \
    CGIT_SCAN_PATH="/srv/git" \
    CGIT_ABOUT_FILTER="/usr/lib/cgit/filters/about-formatting.sh" \
    CGIT_HEAD_INCLUDE="/usr/share/webapps/cgit/head-include.html" \
    CGIT_CSS="/cgit.css" \
    CGIT_LOGO="/cgit.png" \
    CGIT_CACHE_ROOT="/var/cache/cgit" \
    CGIT_CACHE_SIZE=10000 \
    CGIT_CACHE_ROOT_TTL=60 \
    CGIT_CACHE_REPO_TTL=60 \
    CGIT_CACHE_DYNAMIC_TTL=60 \
    CGIT_CACHE_ABOUT_TTL=60 \
    CGIT_CACHE_SNAPSHOT_TTL=60 \
    CGIT_CACHE_STATIC_TTL=60 \
    CGIT_CACHE_SCANRC_TTL=15 \
    CGIT_NOHEADER=0 \
    CGIT_EMBEDDED=0 \
    CGIT_ENABLE_HTTP_CLONE=1 \
    CGIT_ENABLE_INDEX_LINKS=1 \
    CGIT_ENABLE_INDEX_OWNER=0 \
    CGIT_ENABLE_REMOTE_BRANCHES=0 \
    CGIT_ENABLE_LOG_FILECOUNT=1 \
    CGIT_ENABLE_LOG_LINECOUNT=1 \
    CGIT_ENABLE_GIT_CONFIG=0 \
    CGIT_ENABLE_BLAME=0 \
    CGIT_ENABLE_COMMIT_GRAPH=0 \
    CGIT_ENABLE_FOLLOW_LINKS=0 \
    CGIT_ENABLE_SUBJECT_LINKS=0 \
    CGIT_ENABLE_TREE_LINENUMBERS=1 \
    CGIT_ENABLE_HTML_SERVING=0 \
    CGIT_ENABLE_FILTER_OVERRIDES=0 \
    CGIT_SIDE_BY_SIDE_DIFFS=1 \
    CGIT_LOCAL_TIME=0 \
    CGIT_NOPLAINEMAIL=0 \
    CGIT_SNAPSHOTS="tar.xz zip" \
    CGIT_ROBOTS="noindex, nofollow" \
    CGIT_VIRTUAL_ROOT="/" \
    CGIT_SECTION_FROM_PATH=0 \
    CGIT_REMOVE_SUFFIX=0 \
    CGIT_SCAN_HIDDEN_PATH=0 \
    CGIT_AGEFILE="info/web/last-modified" \
    CGIT_MAX_REPO_COUNT=50 \
    CGIT_MAX_COMMIT_COUNT=50 \
    CGIT_MAX_MESSAGE_LENGTH=80 \
    CGIT_MAX_REPODESC_LENGTH=80 \
    CGIT_MAX_BLOB_SIZE=0 \
    CGIT_MAX_ATOM_ITEMS=10 \
    CGIT_SUMMARY_BRANCHES=10 \
    CGIT_SUMMARY_LOG=10 \
    CGIT_SUMMARY_TAGS=10 \
    CGIT_BRANCH_SORT="name" \
    CGIT_REPOSITORY_SORT="name" \
    CGIT_SECTION_SORT=1 \
    CGIT_CASE_SENSITIVE_SORT=1 \
    CGIT_RENAMELIMIT=-1 \
    CGIT_CLONE_URL="" \
    GIT_HTTP_EXPORT_ALL=1 \
    GIT_HTTP_TIMEOUT="300s" \
    GIT_HTTP_MAX_BODY_SIZE=0

RUN apk add --no-cache \
    ca-certificates fcgiwrap git git-daemon libzip lua5.4-libs openssl \
    py3-docutils py3-markdown py3-pygments python3 \
    spawn-fcgi tzdata xz zlib \
    && rm -rf /var/cache/apk/* /tmp/*

COPY --from=builder /build-output/usr/share/webapps/cgit/ /usr/share/webapps/cgit/
COPY --from=builder /build-output/usr/lib/cgit/ /usr/lib/cgit/
RUN sed -i "s/style='pastie'/style='monokai'/g" /usr/lib/cgit/filters/html-converters/md2html
COPY cgit/hljs/ /usr/share/webapps/cgit/cgit-css/

COPY cgit/cgit.conf /tmp/cgitrc.tmpl
COPY cgit/theme.css /usr/share/webapps/cgit/cgit-css/theme.css
COPY cgit/head-include.html /usr/share/webapps/cgit/head-include.html
COPY docker-entrypoint.sh /
COPY nginx/nginx.conf /etc/nginx/nginx.conf
COPY nginx/git-http.conf.tmpl /etc/nginx/git-http.conf.tmpl

RUN chmod +x /docker-entrypoint.sh \
    && mkdir -p /var/cache/cgit /srv/git \
    && chown -R nginx:nginx /var/cache/cgit /usr/share/webapps/cgit /tmp/cgitrc.tmpl /etc/nginx \
    && git config --system --add safe.directory '*'

USER nginx

ENTRYPOINT [ "/docker-entrypoint.sh" ]
EXPOSE 8080
STOPSIGNAL SIGQUIT
CMD [ "nginx", "-g", "daemon off;" ]

LABEL org.opencontainers.image.title="cgit-container" \
    org.opencontainers.image.description="CGit ${CGIT_VERSION} built from source on Alpine + Nginx" \
    org.opencontainers.image.version="${CGIT_VERSION}" \
    org.opencontainers.image.source="https://github.com/kushwanth/cgit-container"
