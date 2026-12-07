# docker-cicd-template

A small, production-minded CI/CD template for a Dockerized service. Ships with equivalent pipelines for **GitHub Actions** and **GitLab CI**.

> The sample app is a tiny stdlib Python service. Replace it with your own; the pipeline and deploy script are the point.

## What it does

1. **Test**: lint (ruff) and unit tests on every push and PR.
2. **Build**: multi-tag Docker image (branch, full SHA, semver) pushed to a registry (GHCR on GitHub, GitLab Registry on GitLab), with layer caching.
3. **Deploy**: SSH to a server, pull the new image, restart with Docker Compose, **health-check**, and **roll back automatically** if the new version is unhealthy.

## Layout

```
app/                  sample service (/ and /health)
tests/                unit tests
Dockerfile            non-root image with a HEALTHCHECK
deploy/deploy.sh      runs on the server: pull, up, health check, rollback
deploy/docker-compose.yml
.github/workflows/ci.yml
.gitlab-ci.yml
```

## Setup

### Server (once)
```bash
sudo mkdir -p /opt/app && sudo chown "$USER" /opt/app
# copy deploy/docker-compose.yml to /opt/app/
# make sure Docker + Compose are installed and the registry is reachable
# (private registry? run 'docker login' once on the server)
```

### GitHub Actions
Repo secrets: `DEPLOY_HOST`, `DEPLOY_USER`, `DEPLOY_SSH_KEY` (dedicated deploy key), `DEPLOY_KNOWN_HOSTS` (output of `ssh-keyscan host`).
Create a `production` environment and add required reviewers if you want manual approval before deploy.
The deploy job is **opt-in**: it only runs when the repository variable `ENABLE_DEPLOY` is set to `true` (Settings > Secrets and variables > Actions > Variables). Without it, the pipeline stops after test and build, so a fresh fork stays green.

### GitLab CI
CI/CD variables: `DEPLOY_HOST`, `DEPLOY_USER`, `DEPLOY_SSH_KEY` (masked/protected), `DEPLOY_KNOWN_HOSTS`. The deploy job is manual by default.

## Run locally

```bash
python -m unittest discover -s tests -v
docker build -t demo . && docker run --rm -p 8000:8000 demo
curl localhost:8000/health
```

## Design notes

- Image runs as a **non-root** user; the app port binds to `127.0.0.1` on the host, so put nginx/Caddy in front.
- Deploys use the **immutable commit SHA tag**, never `latest`, so a rollback is exact.
- Use a **dedicated, restricted SSH key** for deploys (ideally limited with `command=` / a deploy-only user).
- Secrets live in the CI secret store, never in the repo.

> Built with the help of AI coding assistants. Configuration is validated with the tools run in this repo's CI workflow (see .github/workflows).

## License
MIT
