#!/bin/sh

set -e

# Emit non-empty optional cgitrc directives mapped from CGIT_* environment variables
emit_optional_cgitrc() {
    while IFS='=' read -r env_name directive; do
        [ -z "$env_name" ] && continue
        [ "${env_name#\#}" != "$env_name" ] && continue
        eval "val=\${$env_name-}"
        if [ -n "$val" ]; then
            printf '%s=%s\n' "$directive" "$val"
        fi
    done <<'EOF'
# Branding & UI
CGIT_ROOT_README=root-readme
CGIT_JS=js
CGIT_LOGO_LINK=logo-link
CGIT_FAVICON=favicon
CGIT_HEADER=header
CGIT_FOOTER=footer
CGIT_NOHEADER=noheader
CGIT_EMBEDDED=embedded

# Caching
CGIT_CACHE_SCANRC_TTL=cache-scanrc-ttl

# Features & display
CGIT_ENABLE_BLAME=enable-blame
CGIT_ENABLE_COMMIT_GRAPH=enable-commit-graph
CGIT_ENABLE_FOLLOW_LINKS=enable-follow-links
CGIT_ENABLE_SUBJECT_LINKS=enable-subject-links
CGIT_ENABLE_TREE_LINENUMBERS=enable-tree-linenumbers
CGIT_ENABLE_HTML_SERVING=enable-html-serving
CGIT_ENABLE_FILTER_OVERRIDES=enable-filter-overrides
CGIT_LOCAL_TIME=local-time
CGIT_NOPLAINEMAIL=noplainemail

# Limits & sorting
CGIT_MAX_COMMIT_COUNT=max-commit-count
CGIT_MAX_MESSAGE_LENGTH=max-message-length
CGIT_MAX_REPODESC_LENGTH=max-repodesc-length
CGIT_MAX_BLOB_SIZE=max-blob-size
CGIT_MAX_ATOM_ITEMS=max-atom-items
CGIT_MAX_STATS=max-stats
CGIT_SUMMARY_BRANCHES=summary-branches
CGIT_SUMMARY_LOG=summary-log
CGIT_SUMMARY_TAGS=summary-tags
CGIT_BRANCH_SORT=branch-sort
CGIT_COMMIT_SORT=commit-sort
CGIT_REPOSITORY_SORT=repository-sort
CGIT_SECTION_SORT=section-sort
CGIT_CASE_SENSITIVE_SORT=case-sensitive-sort
CGIT_RENAMELIMIT=renamelimit

# Filters & MIME
CGIT_SOURCE_FILTER=source-filter
CGIT_COMMIT_FILTER=commit-filter
CGIT_EMAIL_FILTER=email-filter
CGIT_OWNER_FILTER=owner-filter
CGIT_AUTH_FILTER=auth-filter
CGIT_MIMETYPE_FILE=mimetype-file

# Repository discovery & cloning (must precede scan-path)
CGIT_CLONE_URL=clone-url
CGIT_CLONE_PREFIX=clone-prefix
CGIT_REMOVE_SUFFIX=remove-suffix
CGIT_SCAN_HIDDEN_PATH=scan-hidden-path
CGIT_STRICT_EXPORT=strict-export
CGIT_AGEFILE=agefile
CGIT_PROJECT_LIST=project-list
EOF
}

# Check for incoming Nginx server commands or subcommands only
if [ "$1" = "nginx" ] || [ "${1#-}" != "$1" ]; then
    if [ "${1#-}" != "$1" ]; then
        set -- nginx "$@"
    fi

    # Apply defaults for environment variables
    export CGIT_TITLE="${CGIT_TITLE-CGit}"
    export CGIT_DESC="${CGIT_DESC-The hyperfast web frontend for Git repositories}"
    export CGIT_SCAN_PATH="${CGIT_SCAN_PATH-/srv/git}"
    export CGIT_ABOUT_FILTER="${CGIT_ABOUT_FILTER-/usr/lib/cgit/filters/about-formatting.sh}"
    export CGIT_HEAD_INCLUDE="${CGIT_HEAD_INCLUDE-/usr/share/webapps/cgit/head-include.html}"
    export CGIT_CSS="${CGIT_CSS-/cgit.css}"
    export CGIT_LOGO="${CGIT_LOGO-/cgit.png}"
    export CGIT_CACHE_ROOT="${CGIT_CACHE_ROOT:-/var/cache/cgit}"
    export CGIT_CACHE_SIZE="${CGIT_CACHE_SIZE:-10000}"
    export CGIT_CACHE_ROOT_TTL="${CGIT_CACHE_ROOT_TTL:-60}"
    export CGIT_CACHE_REPO_TTL="${CGIT_CACHE_REPO_TTL:-60}"
    export CGIT_CACHE_DYNAMIC_TTL="${CGIT_CACHE_DYNAMIC_TTL:-60}"
    export CGIT_CACHE_ABOUT_TTL="${CGIT_CACHE_ABOUT_TTL:-60}"
    export CGIT_CACHE_SNAPSHOT_TTL="${CGIT_CACHE_SNAPSHOT_TTL:-60}"
    export CGIT_CACHE_STATIC_TTL="${CGIT_CACHE_STATIC_TTL:-60}"
    export CGIT_CACHE_SCANRC_TTL="${CGIT_CACHE_SCANRC_TTL:-15}"
    export CGIT_NOHEADER="${CGIT_NOHEADER:-0}"
    export CGIT_EMBEDDED="${CGIT_EMBEDDED:-0}"
    export CGIT_ENABLE_HTTP_CLONE="${CGIT_ENABLE_HTTP_CLONE:-1}"
    export CGIT_ENABLE_INDEX_LINKS="${CGIT_ENABLE_INDEX_LINKS:-1}"
    export CGIT_ENABLE_INDEX_OWNER="${CGIT_ENABLE_INDEX_OWNER:-0}"
    export CGIT_ENABLE_REMOTE_BRANCHES="${CGIT_ENABLE_REMOTE_BRANCHES:-0}"
    export CGIT_ENABLE_LOG_FILECOUNT="${CGIT_ENABLE_LOG_FILECOUNT:-1}"
    export CGIT_ENABLE_LOG_LINECOUNT="${CGIT_ENABLE_LOG_LINECOUNT:-1}"
    export CGIT_ENABLE_GIT_CONFIG="${CGIT_ENABLE_GIT_CONFIG:-0}"
    export CGIT_ENABLE_BLAME="${CGIT_ENABLE_BLAME:-0}"
    export CGIT_ENABLE_COMMIT_GRAPH="${CGIT_ENABLE_COMMIT_GRAPH:-0}"
    export CGIT_ENABLE_FOLLOW_LINKS="${CGIT_ENABLE_FOLLOW_LINKS:-0}"
    export CGIT_ENABLE_SUBJECT_LINKS="${CGIT_ENABLE_SUBJECT_LINKS:-0}"
    export CGIT_ENABLE_TREE_LINENUMBERS="${CGIT_ENABLE_TREE_LINENUMBERS:-1}"
    export CGIT_ENABLE_HTML_SERVING="${CGIT_ENABLE_HTML_SERVING:-0}"
    export CGIT_ENABLE_FILTER_OVERRIDES="${CGIT_ENABLE_FILTER_OVERRIDES:-0}"
    export CGIT_SIDE_BY_SIDE_DIFFS="${CGIT_SIDE_BY_SIDE_DIFFS:-1}"
    export CGIT_LOCAL_TIME="${CGIT_LOCAL_TIME:-0}"
    export CGIT_NOPLAINEMAIL="${CGIT_NOPLAINEMAIL:-0}"
    export CGIT_SNAPSHOTS="${CGIT_SNAPSHOTS-tar.xz zip}"
    export CGIT_ROBOTS="${CGIT_ROBOTS-noindex, nofollow}"
    export CGIT_VIRTUAL_ROOT="${CGIT_VIRTUAL_ROOT:-/}"
    export CGIT_SECTION_FROM_PATH="${CGIT_SECTION_FROM_PATH:-0}"
    export CGIT_REMOVE_SUFFIX="${CGIT_REMOVE_SUFFIX:-0}"
    export CGIT_SCAN_HIDDEN_PATH="${CGIT_SCAN_HIDDEN_PATH:-0}"
    export CGIT_AGEFILE="${CGIT_AGEFILE:-info/web/last-modified}"
    export CGIT_MAX_REPO_COUNT="${CGIT_MAX_REPO_COUNT:-50}"
    export CGIT_MAX_COMMIT_COUNT="${CGIT_MAX_COMMIT_COUNT:-50}"
    export CGIT_MAX_MESSAGE_LENGTH="${CGIT_MAX_MESSAGE_LENGTH:-80}"
    export CGIT_MAX_REPODESC_LENGTH="${CGIT_MAX_REPODESC_LENGTH:-80}"
    export CGIT_MAX_BLOB_SIZE="${CGIT_MAX_BLOB_SIZE:-0}"
    export CGIT_MAX_ATOM_ITEMS="${CGIT_MAX_ATOM_ITEMS:-10}"
    export CGIT_SUMMARY_BRANCHES="${CGIT_SUMMARY_BRANCHES:-10}"
    export CGIT_SUMMARY_LOG="${CGIT_SUMMARY_LOG:-10}"
    export CGIT_SUMMARY_TAGS="${CGIT_SUMMARY_TAGS:-10}"
    export CGIT_BRANCH_SORT="${CGIT_BRANCH_SORT:-name}"
    export CGIT_REPOSITORY_SORT="${CGIT_REPOSITORY_SORT:-name}"
    export CGIT_SECTION_SORT="${CGIT_SECTION_SORT:-1}"
    export CGIT_CASE_SENSITIVE_SORT="${CGIT_CASE_SENSITIVE_SORT:-1}"
    export CGIT_RENAMELIMIT="${CGIT_RENAMELIMIT:--1}"
    export GIT_HTTP_EXPORT_ALL="${GIT_HTTP_EXPORT_ALL:-1}"
    export GIT_HTTP_TIMEOUT="${GIT_HTTP_TIMEOUT:-300s}"
    export GIT_HTTP_MAX_BODY_SIZE="${GIT_HTTP_MAX_BODY_SIZE:-0}"

    # Generate configuration from environment variables (write to /tmp for rootless access)
    if [ -f /etc/cgitrc ]; then
        cp /etc/cgitrc /tmp/cgitrc
    else
        TMPL_VARS='$CGIT_TITLE $CGIT_DESC $CGIT_ABOUT_FILTER $CGIT_HEAD_INCLUDE $CGIT_CSS $CGIT_LOGO $CGIT_CACHE_ROOT $CGIT_CACHE_SIZE $CGIT_CACHE_ROOT_TTL $CGIT_CACHE_REPO_TTL $CGIT_CACHE_DYNAMIC_TTL $CGIT_CACHE_ABOUT_TTL $CGIT_CACHE_SNAPSHOT_TTL $CGIT_CACHE_STATIC_TTL $CGIT_ENABLE_HTTP_CLONE $CGIT_ENABLE_INDEX_LINKS $CGIT_ENABLE_INDEX_OWNER $CGIT_ENABLE_REMOTE_BRANCHES $CGIT_ENABLE_LOG_FILECOUNT $CGIT_ENABLE_LOG_LINECOUNT $CGIT_ENABLE_GIT_CONFIG $CGIT_SIDE_BY_SIDE_DIFFS $CGIT_SNAPSHOTS $CGIT_ROBOTS $CGIT_VIRTUAL_ROOT $CGIT_SECTION_FROM_PATH $CGIT_MAX_REPO_COUNT'

        drop_pattern='^(about-filter|head-include|css|logo)=$'
        if [ -n "${CGIT_README+set}" ]; then
            drop_pattern="${drop_pattern}|^readme="
        fi

        envsubst "$TMPL_VARS" < /tmp/cgitrc.tmpl | grep -v -E "$drop_pattern" > /tmp/cgitrc

        if [ -n "${CGIT_README+set}" ]; then
            for readme_entry in $CGIT_README; do
                printf 'readme=%s\n' "$readme_entry" >> /tmp/cgitrc
            done
        fi

        emit_optional_cgitrc >> /tmp/cgitrc

        if [ -n "$CGIT_SCAN_PATH" ]; then
            printf '\nscan-path=%s\n' "$CGIT_SCAN_PATH" >> /tmp/cgitrc
        fi
        if [ -n "${CGIT_INCLUDE-}" ]; then
            printf '\ninclude=%s\n' "$CGIT_INCLUDE" >> /tmp/cgitrc
        fi
        if [ -n "${CGIT_EXTRA_CONFIG-}" ]; then
            printf '\n%s\n' "$CGIT_EXTRA_CONFIG" >> /tmp/cgitrc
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
