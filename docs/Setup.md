# Self-hosted Active Collab

This is a non-offical setup for Active-Collab running with Docker.

> You can find the official documentation and the official releases for manual setup
> here: <https://activecollab.com/help/books/self-hosted>

Download the Active-Collab Package and put it to `active-collab-server` directory. This is pre-configured for `activecollab-7.4.375.tar.gz`. If you got a different version you need to update the `Dockerfile`.

## Local Active-Collab Server

Requirements: Linux([Ubuntu](https://ubuntu.com/) 24.04LTS) [Docker](https://www.docker.com/)

Clone the repository

```bash
git clone https://github.com/cschaba/active-collab-server.git
cd active-collab-server
```

Note: For all the next steps you need to `cd active-collab-server`

Create a `env` file to configure the passwords and root url.

```bash
cp env-example env
vi env
```

Example:

```shell
MARIADB_ROOT_PASSWORD=gohfo8thuvi0phahPhai

MARIADB_DATABASE=acdb
MARIADB_USER=acuser
MARIADB_PASSWORD=eThaGe2he5poapah7juj

ROOT_URL=http://localhost:8008
```

Configure the path to put the Docker Volumes by setting the Variable `AC_HOME` and create the directories:

```bash
export AC_HOME=$PWD
bash ./make-data-dirs.sh
```

When running the Service for production make sure to backup these folders regular!

Copy the downloaded Active-Collab Server tar file to here, e.g.

```
cp $HOME/Downloads/activecollab-7.4.375.tar.gz activecollab-7.4.375.tar.gz
```

> Please note: if you get a different version you must modify the `Dockerfile` got make it work!

Build the docker image and startup everything:

```bash
docker compose build
docker compose up -d
```

_(depending on the docker version you may need to call `docker-compose`, with dash)_

Active Collab and Database is now running in background.

To stop the service run:

```bash
docker compose down
```

### Database Access

You can use Adminer for Database Access

<http://localhost:8080/?server=db&username=root&db=mysql&select=user>

> Use "db" as hostname (see `docker-compose.yaml`)!

You should disable the Adminer Service in the `docker-compose.yaml` for production, after setup was successful.

### Setup ActiveCollab

The first setup must be done manually with the setup assistant provided by the AC Developers.

> Find the original documentations
> at <https://activecollab.com/help/books/self-hosted/requirements>

Login <http://localhost:8008/> and run the setup wizard.

![](AcInstaller%20Page%201.png)

All checks should pass

![](AcInstaller%20Page%202.png)

Configure the database connection, use credentials from the `env` File

> Use "db" as hostname (see `docker-compose.yaml`)!

![](AcInstaller%20Page%203.png)

Then connection should work

![](AcInstaller%20Page%204.png)

Setup the first user-account, which is also the owner account:

![](AcInstaller%20Page%205.png)

Then finish the installation

![](AcInstaller%20Page%206.png)

Skip the creation of sample projects

![](AcInstaller%20Page%207.png)

The Server is ready now

![](AcInstaller%20Page%208.png)
