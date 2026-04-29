# <ins>Environment setup</ins>

## Prerequisites
- A machine or VM running a Linux OS such as [Debian 13](https://cdimage.debian.org/debian-cd/current/amd64/iso-cd/debian-13.3.0-amd64-netinst.iso).
- [Docker Engine](https://docs.docker.com/engine/install/debian/#install-using-the-repository) (docker-ce) with the CLI (`docker-ce-cli`) and the Docker Compose plugin (`docker-compose-plugin`) installed.
- Add the following line to `/etc/hosts`:

```text
127.0.0.1    <mylogin>.42.fr  # Replace <mylogin> with your login
```


## Configuration files and secrets
The project is developed in such a way that only environment files needs to be filled to run it. The following files and directories are required:

- A **`.env`** file in the `srcs/` directory:

```bash
# Your 42 login
LOGIN=
# Your 42 login + '.42.fr' (e.g., mylogin.42.fr) must be added to /etc/hosts
DOMAIN_NAME=
# Name of your project
PROJECT_NAME=
# Name for the WordPress database in MariaDB
MYSQL_DATABASE=
```

- A `secrets/` directory at the project root containing the following files:

**`db_root_file.env`**
```bash
# MariaDB root password
MYSQL_ROOT_PASSWORD=
```

**`db_user_file.env`**
```bash
# Mariadb user
MYSQL_USER=
# Mariadb user password
MYSQL_PASSWORD=
```

**`wp_admin_file.env`**
```bash
# Wordpress admin user
WP_ADMIN_USER=
# Wordpress admin password
WP_ADMIN_PASSWORD=
```

**`wp_user_file.env`**
```bash
# Wordpress user
WP_USER_LOGIN=
# Wordpress user password
WP_USER_PASS=
```

# <ins>Build and launch the project</ins>

The Makefile contains targets that abstract Docker Compose commands. To launch the project, run:

```bash
make up

# or
make all

# or simply
make
```

This will create directories for persistent data, build the images, and start the containers.


# <ins>Container and volume management</ins>

Additional Makefile commands are available to manage containers and volumes. Here is the complete list:

```bash
# Stop the containers
make stop

# Start the stopped containers
make start

# Stop and remove the containers
make down

# Remove containers, images, and anonymous volumes
make clean

# Remove containers, images, and all volumes
make fclean

# Clean + build and start containers
make re

# Full clean + build and start containers
make ref

# View output from containers
make logs

# Display a JSON of container states
make check
```

Within the Makefile, you can add your own targets. For example, the **check** target for `make check` is:

```makefile
check:
	docker compose -f ./srcs/docker-compose.yml ps -q \
	| xargs docker inspect --format '{{printf "{\"%s\": %s}\n" (title .Name) (json .State)}}' \
	| jq -s 'add'
```
For each container in the project, the container's state is retrieved using `docker inspect` and formatted using the `--format` option and the `jq` command.

# <ins>Data storage</ins>

Project data is stored in:

* `/home/<mylogin>/data/wp` → WordPress data
* `/home/<mylogin>/data/db` → MariaDB data

These directories are mounted in the containers as **bind mounts**, ensuring that data persists on the host machine even if containers are removed or recreated.
