# <ins>Services</ins>

The stack provides the following services: **Nginx**, **WordPress**, and **MariaDB**. More details are available in `README.md` under the '**Description**' section.

# <ins>Start and Stop</ins>

Before starting the project, make sure the `.env` files in the `srcs/` and `srcs/secrets/` directories are properly filled.

```bash
# Start the project
make

# Stop the project
make down

# Remove containers, images, and volumes
make fclean
```

# <ins>Website access</ins>

To access the website, open your browser and go to:

```
https://<mylogin>.42.fr
```

where `<mylogin>` is the value of the `LOGIN` variable specified in the `srcs/.env` file.

The WordPress administrator panel is accessible at:

```
https://<mylogin>.42.fr/wp-admin
```

# <ins>Manage credentials</ins>

Credentials are located in the `srcs/secrets/` directory. There are four files:

* `db_root_file.env` – MariaDB root credentials
* `db_user_file.env` – MariaDB user credentials
* `wp_admin_file.env` – WordPress admin credentials
* `wp_user_file.env` – WordPress user credentials

# <ins>Check services</ins>

To check the state of the services, run:

```bash
# Check services state
make check
```
