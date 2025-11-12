# SvelteKit + FastAPI + Mosquitto + dnsmasq + Nginx in single Docker image

## Build locally
docker build -t local/sveltekit-fastapi:dev .

## Run locally (ports adjust as needed)
docker run --rm -p 80:80 -p 1883:1883 local/sveltekit-fastapi:dev

## CI/CD
Push to main. GitHub Actions builds and pushes to GHCR (ghcr.io/<OWNER>/sveltekit-fastapi:latest).


## Running python app locally
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
