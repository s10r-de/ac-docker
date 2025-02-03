#!/bin/bash

if [ -z "$AC_HOME" ]; then
  echo "You need to setup \$AC_HOME!"
  exit 1
fi

mkdir -p "$AC_HOME/volumes/mariadb"
mkdir -p "$AC_HOME/volumes/mariadb_backup"
mkdir -p "$AC_HOME/volumes/activecollab/"
mkdir -p "$AC_HOME/volumes/activecollab/config"
mkdir -p "$AC_HOME/volumes/activecollab/upload"
mkdir -p "$AC_HOME/volumes/activecollab/thumbnails"

echo "!! you need to change owner to www-data:www-data for \$AC_HOME/activecollab !!"
