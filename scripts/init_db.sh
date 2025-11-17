#!/usr/bin/env bash

set -x
set -eo pipefail

if ! [ -x "$(command -v psql)" ]; then
    >&2 echo "Error: psql is not installed" 
    >&2 echo "install or open executable power on psql"
    exit 1
fi

if ! [ -x "$(command -v sqlx)" ]; then 
    >&2 echo "Error: sqlx is not installed"
    >&2 echo " install sqlx-cli with cargo"
    exit 1
fi

# check if the db is custom with name user password db name and port
DB_USER=${POSTGRES_USER:=postgres}
DB_PASSWORD=${POSTGRES_PASSWORD:=password}
DB_NAME=${POSTGRES_DB:=newsletter}
DB_PORT=${POSTGRES_PORT:=5432}

#launch postgres with docker conteneur 
#-d lance le conteneurde l'image postgres en arriere-plan et redonne la main sur le terminal
# la derniere ligne est executée dans le conteneur après son lancement
# on définit le nombre max de connexion simultanées à 1000

if [[ -z "${SKIP_DOCKER}" ]]
 then
    docker run \
    -e POSTGRES_USER=${DB_USER} \
    -e POSTGRES_PASSWORD=${DB_PASSWORD} \
    -e POSTGRES_NAME=${DB_NAME} \
    -p "${DB_PORT}":5432 \
    -d postgres \
    postgres -N 1000
fi

until pg_isready -h localhost -p 5432 -U postgres; do
    >&2 echo "Posgres DB is still unavailable - wait !"
    sleep 1
done

export DATABASE_URL=postgres://${DB_USER}:${DB_PASSWORD}@127.0.0.1:${DB_PORT}/${DB_NAME}

sqlx database create
sqlx migrate run
