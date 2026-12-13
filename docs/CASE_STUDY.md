# Case study

## Infrastructure

- **Server:** Ubuntu 26.04 LTS, administered through a non-root user with key-only SSH (password login disabled).
- **Firewall:** ufw allows only ports 22, 80 and 443.
- **Containers:** Docker Compose runs n8n, Postgres and Caddy. Only Caddy publishes ports to the host; n8n and Postgres are reachable only on the internal Docker network. This matters because Docker-published ports bypass ufw.
- **n8n:** pinned to version 3.5.6, so upgrades happen on purpose, not by accident.
- **Postgres 17:** has a health check, and n8n waits for it to pass before starting.
- **HTTPS:** Caddy obtains and renews Let's Encrypt certificates automatically.
