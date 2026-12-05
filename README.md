# cgit-container

A lightweight container image for [CGit](https://git.zx2c4.com/cgit/about/), built from source on Alpine Linux and powered by Nginx. Designed for a minimal footprint, this image uses Alpine Linux and always tracks the latest stable release of Nginx.

## Quick Start

Run the container locally by mounting your repositories:

```sh
podman run --rm -it -p 8080:8080 -v /my/repos/:/srv/git/:ro cgit-container:latest
```

## Volumes & Paths

| Path | Description |
|------|-------------|
| `/etc/cgitrc` | CGit configuration file (dynamically generated at startup) |
| `/srv/git` | Mount your Git repositories here |
| `/var/cache/cgit` | HTML cache (mount as `tmpfs` for optimal performance) |

## Environment Variables

All `cgitrc` environment variables are ignored if you mount your own `/etc/cgitrc`. Optional variables marked with default `""` (unset) are only written to `/tmp/cgitrc` when non-empty.

### Container & Smart HTTP

| Variable | Default | Description |
|----------|---------|-------------|
| `CGIT_WORKERS` | `1` | Number of `fcgiwrap` workers (max `4`) |
| `CGIT_ENABLE_HTTP_CLONE` | `1` | `enable-http-clone`: Enable HTTP/HTTPS cloning (`1` to enable, `0` to disable both UI URLs and Smart HTTP endpoint) |
| `GIT_HTTP_EXPORT_ALL` | `1` | Export all repositories for HTTP cloning (`1`/`true` for all repos, `0` to require `git-daemon-export-ok` per repo) |
| `GIT_HTTP_TIMEOUT` | `300s` | FastCGI read timeout for `git-http-backend` |
| `GIT_HTTP_MAX_BODY_SIZE` | `0` | Nginx `client_max_body_size` for Git HTTP requests (`0` = unlimited) |

### Branding & UI

| Variable | Default | Description |
|----------|---------|-------------|
| `CGIT_TITLE` | `CGit` | `root-title`: Main page title |
| `CGIT_DESC` | `The hyperfast web frontend for Git repositories` | `root-desc`: Main page description |
| `CGIT_ROOT_README` | `""` | `root-readme`: File rendered as the root index about page |
| `CGIT_CSS` | `/cgit.css` | `css`: Stylesheet URL (set `""` to omit) |
| `CGIT_JS` | `""` | `js`: Optional JavaScript file URL (e.g. `/cgit.js` for dynamic commit ages) |
| `CGIT_LOGO` | `/cgit.png` | `logo`: Logo image URL (set `""` to omit) |
| `CGIT_LOGO_LINK` | `""` | `logo-link`: Target URL when clicking the logo |
| `CGIT_FAVICON` | `""` | `favicon`: Favicon URL |
| `CGIT_HEAD_INCLUDE` | `/usr/share/webapps/cgit/head-include.html` | `head-include`: HTML file injected into `<head>` (set `""` to disable the built-in dark theme) |
| `CGIT_HEADER` | `""` | `header`: File injected at the top of the page body |
| `CGIT_FOOTER` | `""` | `footer`: File injected at the bottom of the page body |
| `CGIT_NOHEADER` | `0` | `noheader`: Omit the standard page header (`1` or `0`) |
| `CGIT_EMBEDDED` | `0` | `embedded`: Output an HTML fragment without `<html>`/`<body>` (`1` or `0`) |
| `CGIT_ROBOTS` | `noindex, nofollow` | `robots`: Value for `<meta name="robots">` |
| `CGIT_VIRTUAL_ROOT` | `/` | `virtual-root`: Base URL path for CGit virtual URLs |
| `CGIT_README` | *(28 default patterns)* | `readme`: Space-separated list of readme patterns (e.g. `:README.md :README.txt`; set `""` to disable) |

### Caching

| Variable | Default | Description |
|----------|---------|-------------|
| `CGIT_CACHE_ROOT` | `/var/cache/cgit` | `cache-root`: Cache directory path |
| `CGIT_CACHE_SIZE` | `10000` | `cache-size`: Maximum number of cached entries (`0` disables caching) |
| `CGIT_CACHE_ROOT_TTL` | `60` | `cache-root-ttl`: TTL in minutes for the root index page |
| `CGIT_CACHE_REPO_TTL` | `60` | `cache-repo-ttl`: TTL in minutes for repository summary pages |
| `CGIT_CACHE_DYNAMIC_TTL` | `60` | `cache-dynamic-ttl`: TTL in minutes for dynamic pages |
| `CGIT_CACHE_ABOUT_TTL` | `60` | `cache-about-ttl`: TTL in minutes for about pages |
| `CGIT_CACHE_SNAPSHOT_TTL` | `60` | `cache-snapshot-ttl`: TTL in minutes for snapshot archives |
| `CGIT_CACHE_STATIC_TTL` | `60` | `cache-static-ttl`: TTL in minutes for static/immutable SHA pages |
| `CGIT_CACHE_SCANRC_TTL` | `15` | `cache-scanrc-ttl`: TTL in minutes for `scan-path` repository discovery |

### Features & Display

| Variable | Default | Description |
|----------|---------|-------------|
| `CGIT_ENABLE_INDEX_LINKS` | `1` | `enable-index-links`: Show summary/log/tree links on the index page |
| `CGIT_ENABLE_INDEX_OWNER` | `0` | `enable-index-owner`: Show repository owner column on the index page |
| `CGIT_ENABLE_REMOTE_BRANCHES` | `0` | `enable-remote-branches`: Show remote-tracking branches |
| `CGIT_ENABLE_LOG_FILECOUNT` | `1` | `enable-log-filecount`: Show changed file count in commit log |
| `CGIT_ENABLE_LOG_LINECOUNT` | `1` | `enable-log-linecount`: Show added/removed line counts in commit log |
| `CGIT_ENABLE_GIT_CONFIG` | `0` | `enable-git-config`: Read per-repo `cgit.*` settings from Git config |
| `CGIT_ENABLE_BLAME` | `0` | `enable-blame`: Enable line-by-line blame view (`1` or `0`) |
| `CGIT_ENABLE_COMMIT_GRAPH` | `0` | `enable-commit-graph`: Show ASCII commit graph in log view (`1` or `0`) |
| `CGIT_ENABLE_FOLLOW_LINKS` | `0` | `enable-follow-links`: Show follow links for file history across renames (`1` or `0`) |
| `CGIT_ENABLE_SUBJECT_LINKS` | `0` | `enable-subject-links`: Use commit subjects for parent links (`1` or `0`) |
| `CGIT_ENABLE_TREE_LINENUMBERS` | `1` | `enable-tree-linenumbers`: Render line numbers in tree blob view (`1` or `0`) |
| `CGIT_ENABLE_HTML_SERVING` | `0` | `enable-html-serving`: Serve HTML files with `text/html` in `/plain` (`1` or `0`) |
| `CGIT_ENABLE_FILTER_OVERRIDES` | `0` | `enable-filter-overrides`: Allow per-repo filter overrides (`1` or `0`) |
| `CGIT_SIDE_BY_SIDE_DIFFS` | `1` | `side-by-side-diffs`: Use side-by-side diffs by default (`1` or `0`) |
| `CGIT_LOCAL_TIME` | `0` | `local-time`: Display timestamps in server local time instead of UTC (`1` or `0`) |
| `CGIT_NOPLAINEMAIL` | `0` | `noplainemail`: Hide plain email addresses (`1` or `0`) |
| `CGIT_SNAPSHOTS` | `tar.xz zip` | `snapshots`: Space-separated snapshot archive formats (set `""` to disable) |

### Limits & Sorting

| Variable | Default | Description |
|----------|---------|-------------|
| `CGIT_MAX_REPO_COUNT` | `50` | `max-repo-count`: Maximum repositories displayed per index page |
| `CGIT_MAX_COMMIT_COUNT` | `50` | `max-commit-count`: Maximum commits displayed per log page |
| `CGIT_MAX_MESSAGE_LENGTH` | `80` | `max-message-length`: Maximum commit subject length in log view |
| `CGIT_MAX_REPODESC_LENGTH` | `80` | `max-repodesc-length`: Maximum repository description length on index |
| `CGIT_MAX_BLOB_SIZE` | `0` | `max-blob-size`: Maximum blob size (KB) rendered by CGit (`0` = unlimited) |
| `CGIT_MAX_ATOM_ITEMS` | `10` | `max-atom-items`: Maximum entries in Atom feeds |
| `CGIT_MAX_STATS` | `""` | `max-stats`: Enable repository stats (`week`, `month`, `quarter`, or `year`; unset disables) |
| `CGIT_SUMMARY_BRANCHES` | `10` | `summary-branches`: Number of branches shown on summary page |
| `CGIT_SUMMARY_LOG` | `10` | `summary-log`: Number of commits shown on summary page |
| `CGIT_SUMMARY_TAGS` | `10` | `summary-tags`: Number of tags shown on summary page |
| `CGIT_BRANCH_SORT` | `name` | `branch-sort`: Branch sort order (`name` or `age`) |
| `CGIT_COMMIT_SORT` | `""` | `commit-sort`: Commit sort order (`date` or `topo`; unset uses `git log` default) |
| `CGIT_REPOSITORY_SORT` | `name` | `repository-sort`: Repository sort order (`name` or `age`) |
| `CGIT_SECTION_SORT` | `1` | `section-sort`: Sort sections alphabetically (`1` or `0`) |
| `CGIT_CASE_SENSITIVE_SORT` | `1` | `case-sensitive-sort`: Case-sensitive sorting (`1` or `0`) |
| `CGIT_RENAMELIMIT` | `-1` | `renamelimit`: Maximum files compared for rename detection in diffs (`-1` = Git default) |

### Filters & MIME

| Variable | Default | Description |
|----------|---------|-------------|
| `CGIT_ABOUT_FILTER` | `/usr/lib/cgit/filters/about-formatting.sh` | `about-filter`: Filter script for about/readme pages (set `""` to disable) |
| `CGIT_SOURCE_FILTER` | `""` | `source-filter`: Server-side source filter (e.g. `/usr/lib/cgit/filters/syntax-highlighting.py`) |
| `CGIT_COMMIT_FILTER` | `""` | `commit-filter`: Filter script for commit messages |
| `CGIT_EMAIL_FILTER` | `""` | `email-filter`: Filter script for author/committer emails |
| `CGIT_OWNER_FILTER` | `""` | `owner-filter`: Filter script for repository owners |
| `CGIT_AUTH_FILTER` | `""` | `auth-filter`: Custom authentication filter script |
| `CGIT_MIMETYPE_FILE` | `""` | `mimetype-file`: Path to MIME types file (e.g. `/etc/mime.types`) |

### Repository Discovery, Cloning & Extra Config

| Variable | Default | Description |
|----------|---------|-------------|
| `CGIT_SCAN_PATH` | `/srv/git` | `scan-path`: Directory scanned by CGit and served by `git-http-backend` (set `""` to omit) |
| `CGIT_CLONE_URL` | `""` | `clone-url`: Custom `clone-url` template (e.g. `https://$HTTP_HOST/$CGIT_REPO_URL ssh://git@$HTTP_HOST/$CGIT_REPO_URL`) |
| `CGIT_CLONE_PREFIX` | `""` | `clone-prefix`: Space-separated base URLs used to construct clone URLs |
| `CGIT_SECTION_FROM_PATH` | `0` | `section-from-path`: Path depth used to group repositories into sections (`0` disables) |
| `CGIT_REMOVE_SUFFIX` | `0` | `remove-suffix`: Strip `.git` suffix from displayed repository names (`1` or `0`) |
| `CGIT_SCAN_HIDDEN_PATH` | `0` | `scan-hidden-path`: Include dot-prefixed directories when scanning (`1` or `0`) |
| `CGIT_STRICT_EXPORT` | `""` | `strict-export`: Filename required inside each repository to expose it (e.g. `git-daemon-export-ok`) |
| `CGIT_AGEFILE` | `info/web/last-modified` | `agefile`: Relative path to repository last-modified timestamp file |
| `CGIT_PROJECT_LIST` | `""` | `project-list`: File listing repositories to include when scanning |
| `CGIT_INCLUDE` | `""` | `include`: Path to an additional `cgitrc` file included after `scan-path` |
| `CGIT_EXTRA_CONFIG` | `""` | Raw multi-line `cgitrc` directives appended at the end (e.g. `mimetype.*`, `repo.*`) |

## HTTP Cloning & Reverse Proxy

Smart HTTP cloning (`git clone`) is built into the container via `git-http-backend` and works out of the box—even with `/srv/git` mounted read-only.

When placing this container behind a TLS-terminating reverse proxy (such as Caddy or Nginx), simply proxy requests to port `8080` and forward the `Host` and `X-Forwarded-Proto` headers (Caddy does this automatically). CGit will automatically display `https://` clone URLs.

To fully customize CGit or Nginx, you can mount your own config files to `/etc/cgitrc` or `/etc/nginx/nginx.conf`.

## Theme Features

This image ships with a modernized, [GitHub-inspired dark theme](https://www.hackitu.de/cgithub/) out of the box. Key features include:

- A consistent, modern dark UI across all pages
- Improved readability with an updated system font stack
- Integration of [Octicon](https://primer.style/foundations/icons) SVG tab icons
- GitHub-style diff styling, responsive layouts, and branch/tag decorations
- Fast, client-side syntax highlighting via bundled [highlight.js](https://highlightjs.org/) (zero external requests)

*Note: To disable the custom theme, set `CGIT_HEAD_INCLUDE=""` or override the `head-include` directive by mounting a custom `/etc/cgitrc`.*

## Credits

- Theme adapted from [cgithub](https://www.hackitu.de/cgithub/) by hackitu.de
- Container architecture inspired by [joseluisq/alpine-cgit](https://github.com/joseluisq/alpine-cgit)

## License

This project is licensed under the [MIT License](LICENSE).  
*Note: CGit and Git (compiled within the container) are distributed under the GPLv2 license.*
