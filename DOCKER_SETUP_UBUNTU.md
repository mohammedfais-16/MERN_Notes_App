# Docker Setup for Ubuntu 24.04

## Quick Fix for Current Issue

The docker-compose.yml has been fixed to work with older Docker Compose versions. You can now run:

```bash
docker compose up -d
```

## Alternative: Install Docker Compose v2 (Recommended)

If you continue to have issues, install Docker Compose v2:

### Option 1: Install Docker Desktop (includes Docker Compose v2)

```bash
# Install Docker from official repository
sudo apt-get update
sudo apt-get install -y ca-certificates curl gnupg lsb-release

# Add Docker's official GPG key
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

# Set up the repository
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# Install Docker Engine, containerd, and Docker Compose
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# Add your user to docker group
sudo usermod -aG docker $USER
newgrp docker

# Verify installation
docker --version
docker compose version
```

### Option 2: Standalone Docker Compose v2

```bash
# Download Docker Compose v2
sudo mkdir -p /usr/local/lib/docker/cli-plugins
sudo curl -SL https://github.com/docker/compose/releases/latest/download/docker-compose-linux-x86_64 -o /usr/local/lib/docker/cli-plugins/docker-compose

# Make it executable
sudo chmod +x /usr/local/lib/docker/cli-plugins/docker-compose

# Verify
docker compose version
```

## Current Status

You're using:
- **Podman** with docker-compose compatibility (v1.29.2)
- The docker-compose.yml has been fixed to work with this version

## Troubleshooting

### If you get permission errors:
```bash
sudo usermod -aG docker $USER
newgrp docker
```

### If you get "command not found" errors:
```bash
# Check if docker is in PATH
which docker
which docker-compose

# Try using full paths or aliases
sudo docker compose up -d
```

### If services fail to start:
```bash
# Check logs
docker compose logs

# Check specific service logs
docker compose logs backend
docker compose logs mongodb
```

## Next Steps

1. Try running `docker compose up -d` again
2. Check service status: `docker compose ps`
3. View logs: `docker compose logs -f`
4. Test endpoints once services are up

