*This project has been created as part of the 42 curriculum by **zmeliani***

# <ins>Description</ins>

The purpose of the `Inception` project is to design and deploy a containerized infrastructure using Docker. This infrastructure is composed of three distinct services: `Nginx`, `WordPress`, and `MariaDB`.

The system hosts a WordPress web application connected to a MariaDB database to ensure data persistence. Incoming HTTP requests are handled by Nginx, which operates as a web server and reverse proxy, forwarding requests to the appropriate service.

Each service is built from the latest stable lightweight **Debian** base image (bookworm-slim), with only the required packages defined in dedicated **Dockerfiles**. This ensures a minimal, performant, and robust configuration.

<br>

# <ins>Instructions</ins>

Be lazy — just run `make`, the Makefile will do the rest.

But remember to fill in the **`*.env.example`** files in **srcs/** and **srcs/secrets/** directories. Don't forget to retrieve '**.example**' suffix — I'm sure you would do it anyway, right?

OHHHH, and be sure to have Docker on your machine — otherwise, how do you expect it to work?

For more details about execution go check `USER_DOC.md`.

<br>

# <ins>Ressources</ins>
Here is a collection of useful documentation to help understand Dockerfiles and Compose files, and to assist with configuring the different services.

## Docker

`Dockerfile`
- https://docs.docker.com/reference/dockerfile/

`Compose file`
- https://docs.docker.com/reference/compose-file/

`Volumes`
- https://docs.docker.com/reference/compose-file/volumes/
- https://docs.docker.com/reference/compose-file/services/#volumes

`Secrets`
- https://docs.docker.com/reference/compose-file/secrets/
- https://docs.docker.com/reference/compose-file/services/#secrets
- https://docs.docker.com/compose/how-tos/use-secrets/


## NGINX
- https://nginx.org/en/docs/
- https://wiki.debian.org/Nginx/DirectoryStructure#A.2Fetc.2Fnginx.2F

## Wordpress
- https://developer.wordpress.org/cli/commands/
- https://www.php.net/manual/en/install.fpm.php


## MariaDB
- https://mariadb.com/docs/server/clients-and-utilities/mariadb-client/mariadb-command-line-client
- https://mariadb.com/docs/server/server-management/automated-mariadb-deployment-and-administration/docker-and-mariadb/mariadb-server-docker-official-image-environment-variables

## AI Use
AI was used for the following purposes:
- Understanding the concepts related to the project (Docker, images, containers, service configuration, etc.)
- Debugging docker-entrypoint.sh files
- Improving and correcting README.md syntax

<br>

# <ins>Project description<ins>

Docker simplifies the deployment of applications in self-contained environments that include all necessary dependencies.

## Virtual Machines vs Docker

A virtual machine (VM) is a guest operating system (kernel + userspace) running on virtual hardware. It is managed by a hypervisor. The hypervisor acts as a bridge: between the VM and the physical hardware (bare metal) for Type 1 or between the VM and the host kernel for type 2 (e.g. VirtualBox). So, a Type 2 hypervisor runs as a process within the host OS, whereas a Type 1 hypervisor runs directly on the hardware and performs kernel-like functions.

Docker is a platform for container orchestration that enables applications to run in isolated, self-contained environments. A container is a runnable instance of an image, which packages dependencies required to run the application. In this way, a Docker image provides the userspace environment of an operating system while sharing the host kernel, improving portability, reproducibility, and deployment efficiency across systems.

In short, a virtual machine runs a complete operating system on virtualized hardware, when a container provides a confined userspace that shares the host OS kernel.

```
    Virtual machine                     Docker container
+----------------------+            +----------------------+
|       Guest OS       |            | Container userspace  |
| (kernel + userspace) |            | (app & dependencies) |
+----------------------+            +----------------------+
           |                                   |
           V                                   V
+----------------------+            +----------------------+
|      Hypervisor      |            |      Host kernel     |
+----------------------+            +----------------------+
           |                                   |
           V                                   V
+----------------------+            +----------------------+
|     Host kernel      |            |       Hardware       |
+----------------------+            +----------------------+
           |
           V
+----------------------+
|       Hardware       |
+----------------------+
```

## Secrets vs Environment Variables

Docker secrets are mounted as **read-only files** within a container, typically under "/run/secrets/", and are accessible only during container's runtime. Once the container is stopped or removed, secrets are automatically unmounted, limiting their exposure.

Environement variables are **key-value pairs** injected in container at creation time. They are stored in clear text within the container and can be accessed by any running process inside it.

In short, Docker secrets provide an ephemeral and comparatively more secure[<sup>1</sup>](#fn1) way to supply sensitive data to containers, whereas environment variables offer a flexible approach for managing non-sensitive configuration.

<a id="fn1"><sup>1</sup></a>*Considered secure in the sense that they are read-only and only accessible during a container’s runtime. Unlike Docker Swarm, Docker Compose does not encrypt secrets (e.g., via TLS) either at rest or during transfer.*

## Docker Network vs Host Network

A Docker network typically refers to a **virtual network** bridge that assigns a unique IP address to each container and allows containers on the same network to communicate with one another. Therefore containers are isolated from the host system network.

The host network corresponds to the native network of the Docker host. Containers using the host network share the host’s network stack, including its IP address and port space. While this configuration may improve networking performance, it does so at the expense of security, isolation, and deployment flexibility.


## Docker Volumes vs Bind Mounts

A Docker volume is a **filesystem** created and managed by Docker. It exists independently of the container's, is typically under "/var/lib/docker/volumes/", and is intended for **persistent data storage** beyond the container(s) lifecycle.

A bind mount refers to a portion of the **host filesystem** being mounted into one or more containers. This enables **file sharing** between the host and the container(s). The mounted filesystem remains owned and managed by the host.
