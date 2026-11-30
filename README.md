# cgit-container

A lightweight Docker container for [CGit](https://git.zx2c4.com/cgit/about/), built from source on Alpine Linux and powered by Nginx. Designed for a minimal footprint, this image uses Alpine Linux and always tracks the latest stable release of Nginx.

## Quick Start

Run the container locally by mounting your repositories:

```sh
docker run --rm -it -p 8080:8080 -v /my/repos/:/srv/git/:ro cgit-container:latest
```

## Volumes & Paths

| Path | Description |
|------|-------------|
| `/etc/cgitrc` | CGit configuration file (dynamically generated at startup) |
| `/srv/git` | Mount your Git repositories here |
| `/var/cache/cgit` | HTML cache (mount as `tmpfs` for optimal performance) |

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `CGIT_TITLE` | `CGit` | Main page title |
| `CGIT_DESC` | `The hyperfast web frontend for Git repositories` | Main page description |
| `CGIT_WORKERS` | `1` | Number of `fcgiwrap` workers (max `4`) |
| `CGIT_SCAN_PATH` | `/srv/git` | Directory scanned by CGit and served by `git-http-backend` |
| `CGIT_MAX_REPO_COUNT` | `50` | Maximum number of repositories displayed per page |
| `CGIT_ENABLE_HTTP_CLONE` | `1` | Enable HTTP/HTTPS cloning (`1` to enable, `0` to disable both UI URLs and Smart HTTP endpoint) |
| `CGIT_CLONE_URL` | `""` | Optional custom `clone-url` template (e.g. `https://$HTTP_HOST/$CGIT_REPO_URL ssh://git@$HTTP_HOST/$CGIT_REPO_URL`) |
| `GIT_HTTP_EXPORT_ALL` | `1` | Export all repositories for HTTP cloning (`1`/`true` for all repos, `0` to require `git-daemon-export-ok` per repo) |
| `GIT_HTTP_TIMEOUT` | `300s` | FastCGI read timeout for `git-http-backend` |
| `GIT_HTTP_MAX_BODY_SIZE` | `0` | Nginx `client_max_body_size` for Git HTTP requests (`0` = unlimited) |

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

*Note: To disable the custom theme, override the `head-include` directive by mounting a custom `cgitrc`.*

## Credits

- Theme adapted from [cgithub](https://www.hackitu.de/cgithub/) by hackitu.de
- Container architecture inspired by [joseluisq/alpine-cgit](https://github.com/joseluisq/alpine-cgit)

## License

This project is licensed under the [MIT License](LICENSE).  
*Note: CGit and Git (compiled within the container) are distributed under the GPLv2 license.*
