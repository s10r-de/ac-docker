#!/bin/bash

if [ -z "$AC_HOME" ]; then
  echo "You need to setup \$AC_HOME!"
  exit 1
fi

mkdir -p "$AC_HOME/data/mariadb"
mkdir -p "$AC_HOME/data/mariadb_backup"
mkdir -p "$AC_HOME/data/activecollab/"
mkdir -p "$AC_HOME/data/activecollab/config"
mkdir -p "$AC_HOME/data/activecollab/upload"
mkdir -p "$AC_HOME/data/activecollab/thumbnails"
