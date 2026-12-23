# Minecraft Server

This repository contains the configuration for a Minecraft Java Edition server running in a Docker container. The image is built from a Java base image and the official Minecraft server application.

The project was created for educational purposes.

## Table of Contents

- [Prerequisites](#prerequisites)
- [Quickstart](#quickstart)
- [Technology Stack](#technology-stack)
- [Available Features](#available-features)
- [Project Structure](#project-structure)
- [Usage](#usage)
- [Testing](#testing)

## Prerequisites

- Git
- An SSH key configured for your GitHub account
- Docker and Docker Compose
- An Ubuntu VM or another system that supports Docker
- Internet access to download the Java image and Minecraft server
- Sufficient memory for Java and the operating system
- Access to TCP port 8888 for external connections

## Quickstart

1. Clone the repository's default branch using SSH:

   ```bash
   git clone git@github.com:C-L-A-Y-2-1/minecraft-server.git
   cd minecraft-server
   ```

2. Create your local configuration:

   ```bash
   cp example.env .env
   ```

   Read the [Minecraft EULA](https://www.minecraft.net/en-us/eula). If you agree, change `EULA=false` to `EULA=true` in `.env`. The entrypoint creates `eula.txt` when the container starts. Without explicit acceptance, it exits instead of starting the server.

3. Build the image and start the server:

   ```bash
   docker compose up --build -d
   ```

4. Check the status and logs:

   ```bash
   docker compose ps -a
   docker compose logs --tail 30 mc-server
   ```

   The server is ready when the logs show `Done`.

5. Connect to the VM using its public IP address and port `8888`. The cloud firewall and VM firewall must allow the connection.

### Setup checklist

- [ ] Install Git, Docker, and Docker Compose, and configure GitHub SSH access.
- [ ] Clone the repository and copy `example.env` to `.env`.
- [ ] Read the Minecraft EULA and set `EULA=true` only if you agree.
- [ ] Build and start the server with Docker Compose.
- [ ] Check the logs for `Done` and test the connection to the server.

## Technology Stack

| Area | Technology |
| --- | --- |
| Server | Minecraft Java Edition 26.4.1 |
| Runtime | Java 25 |
| Containerization | Docker and Docker Compose |
| Base image | Eclipse Temurin 25 JRE |
| Host | Ubuntu VM |

## Available Features

- Builds a Minecraft server image without a prebuilt Minecraft image
- Exposes the server on host TCP port 8888
- Stores world and server data in a Docker named volume
- Configures Java memory and EULA acceptance through `.env`
- Restarts the container when it exits with an error

## Project Structure

- `Dockerfile`: Instructions for building the server image.
- `docker-compose.yaml`: Service, port, storage, memory, and restart configuration.
- `entrypoint.sh`: Checks EULA acceptance and starts the server.
- `example.env`: Example environment settings to copy to `.env`.
- `.dockerignore`: Excludes local data and configuration from the Docker build context.
- `.gitignore`: Excludes local server data, secrets, and other generated files from Git.
- `README.md`: Project documentation.

The `minecraft-data` named volume contains the EULA file, server configuration, and world data. The local `.env` file is not committed to Git.

## Usage

### Managing the server

Run these commands from the project directory:

```bash
# Start the server
docker compose up -d

# View status
docker compose ps -a

# View logs
docker compose logs -f mc-server

# Restart the server
docker compose restart mc-server

# Stop the server
docker compose stop
```

Press `Ctrl+C` to stop following the logs. This does not stop the server.

### Memory

The `JAVA_TOOL_OPTIONS` setting in `.env` configures Java memory:

```dotenv
JAVA_TOOL_OPTIONS=-Xms512M -Xmx1G
```

`-Xms` sets the initial Java heap size; `-Xmx` sets the maximum heap size. The container and host may need additional memory.

After changing the setting, apply the Compose configuration:

```bash
docker compose up -d
```

### Port and network access

Compose maps TCP port `8888` on the host to port `25565` in the container. To use another external port, change the left side of the mapping in `docker-compose.yaml` and apply the change with `docker compose up -d`.

Allow the chosen TCP port in the cloud provider's firewall and any applicable host firewall. Restrict access where appropriate and do not publish credentials or VM IP addresses in the repository.

### Server data and configuration

The Docker-managed `minecraft-data` named volume is mounted at `/data`, the container's working directory. Minecraft stores its world and configuration there. The volume persists when the container is replaced, but it is not a backup. Avoid `docker compose down --volumes` unless you intend to delete the volume and its data.

If you previously used the local `server-data` directory, switching to the named volume does not automatically copy that data. Keep a backup of the old directory and migrate its contents separately before relying on the new volume.

To edit `server.properties`, first stop the server and copy the file from the stopped container:

```bash
docker compose stop mc-server
docker cp "$(docker compose ps -aq mc-server):/data/server.properties" ./server.properties
```

Edit the local copy, then copy it back and start the server:

```bash
docker cp ./server.properties "$(docker compose ps -aq mc-server):/data/server.properties"
docker compose start mc-server
```

To back up the volume contents, stop the server and copy its data to a separate directory:

```bash
docker compose stop mc-server
mkdir -p backups/minecraft-data
docker cp "$(docker compose ps -aq mc-server):/data/." backups/minecraft-data/
docker compose start mc-server
```

Use an empty backup directory for each backup and keep copies on separate storage. These commands require the Compose container to exist; start it at least once before copying its data.

### Minecraft version

The Dockerfile specifies the server download URL, checksum, and version label. When changing versions, update all three together using the official Minecraft version information. The version label alone does not select a different server download. Check the required Java version as well.

After changing the Dockerfile, rebuild and recreate the container:

```bash
docker compose up --build -d
```

### Restart policy

The Compose service uses `on-failure`: Docker attempts to restart the container if its main process exits with a non-zero status. A normal exit does not trigger this policy.

## Testing

### Server status

Check the container status and logs:

```bash
docker compose ps -a
docker compose logs --tail 30 mc-server
```

Expected result: the container status is `Up`, and the latest server start ends with a `Done` message.

### External connection

From another computer, use Minecraft Java Edition or the `mcstatus` Python package. With `mcstatus` installed, run:

```bash
python -m mcstatus "<YOUR_VM_IP>:8888" status
```

Replace `<YOUR_VM_IP>`, including the angle brackets, with the VM's public IP address. Expected result: a successful response includes the Minecraft version, server description, player count, and response time.

A TCP connection test alone does not confirm that the Minecraft server responds to its own protocol.

### Persistence

To test a configured setting, use the instructions under [Server data and configuration](#server-data-and-configuration) to change the `motd` value in `server.properties`. Check the description with `mcstatus`, then restart the server:

```bash
docker compose restart mc-server
docker compose logs --tail 30 mc-server
```

After the latest start shows `Done`, check the description again with `mcstatus`. Expected result: the description matches the value configured before the restart.

To check world data without a Minecraft client, create a backup of the volume as described above. Record the checksum of a selected world region file in the backup, restart and stop the server, then copy the same file from the stopped container and calculate its checksum again. If the checksums match, that file is unchanged. Minecraft may legitimately update world files, so a different checksum alone does not establish data loss. Start the server again after the test.

This comparison covers only the selected file. To test a specific in-game change, make a known change in the game and confirm it remains after the restart.

### Failure recovery

Back up world data before testing unexpected termination. In a safe test environment, check the container's restart count:

```bash
docker inspect --format 'Restarts={{.RestartCount}} Status={{.State.Status}}' "$(docker compose ps -aq mc-server)"
```

Simulate an unexpected failure of the container's main process, then run the same command and check the logs. Expected result: the restart count increases, the status returns to `running`, and the latest server start shows `Done`.

Do not manually restart the container during this check: that would not demonstrate automatic recovery.