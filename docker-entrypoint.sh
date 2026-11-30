#!/bin/sh

set -e

# Check for incoming Nginx server commands or subcommands only
if [ "$1" = "nginx" ] || [ "${1#-}" != "$1" ]; then
    if [ "${1#-}" != "$1" ]; then
        set -- nginx "$@"
    fi

    # Apply defaults for environment variables
    export CGIT_TITLE="${CGIT_TITLE:-CGit}"
    export CGIT_DESC="${CGIT_DESC:-The hyperfast web frontend for Git repositories}"
    export CGIT_SCAN_PATH="${CGIT_SCAN_PATH:-/srv/git}"
    export CGIT_MAX_REPO_COUNT="${CGIT_MAX_REPO_COUNT:-50}"
    export CGIT_ENABLE_HTTP_CLONE="${CGIT_ENABLE_HTTP_CLONE:-1}"
    export GIT_HTTP_EXPORT_ALL="${GIT_HTTP_EXPORT_ALL:-1}"
    export GIT_HTTP_TIMEOUT="${GIT_HTTP_TIMEOUT:-300s}"
    export GIT_HTTP_MAX_BODY_SIZE="${GIT_HTTP_MAX_BODY_SIZE:-0}"

    # Generate configuration from environment variables (write to /tmp for rootless access)
    if [ -f /etc/cgitrc ]; then
        cp /etc/cgitrc /tmp/cgitrc
    else
        envsubst '$CGIT_TITLE $CGIT_DESC $CGIT_ENABLE_HTTP_CLONE $CGIT_MAX_REPO_COUNT $CGIT_SCAN_PATH' < /tmp/cgitrc.tmpl > /tmp/cgitrc
        if [ -n "$CGIT_CLONE_URL" ]; then
            printf '\nclone-url=%s\n' "$CGIT_CLONE_URL" >> /tmp/cgitrc
        fi
    fi

    # Configure Git Smart HTTP endpoint in Nginx
    if [ "$CGIT_ENABLE_HTTP_CLONE" = "1" ]; then
        if [ "$GIT_HTTP_EXPORT_ALL" = "1" ] || [ "$GIT_HTTP_EXPORT_ALL" = "true" ]; then
            export GIT_HTTP_EXPORT_PARAM='fastcgi_param GIT_HTTP_EXPORT_ALL "";'
        else
            export GIT_HTTP_EXPORT_PARAM=""
        fi
        envsubst '$CGIT_SCAN_PATH $GIT_HTTP_EXPORT_PARAM $GIT_HTTP_TIMEOUT $GIT_HTTP_MAX_BODY_SIZE' < /etc/nginx/git-http.conf.tmpl > /tmp/git-http.conf
    else
        : > /tmp/git-http.conf
    fi

    # Start fcgiwrap with specified workers (default 1, max 4)
    WORKERS=${CGIT_WORKERS:-1}
    case "$WORKERS" in
        ''|*[!0-9]*) WORKERS=1 ;;
    esac
    [ "$WORKERS" -lt 1 ] && WORKERS=1
    [ "$WORKERS" -gt 4 ] && WORKERS=4

    spawn-fcgi \
        -s /tmp/fcgiwrap.sock \
        -F "$WORKERS" \
        -- /usr/bin/fcgiwrap \
        & exec "$@"
else
    exec "$@"
fi
