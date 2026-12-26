#!/usr/bin/env bash
# Interactive menu for project tasks: Docker (local Postgres and Redis), migrations, studio, reset, deploy.
# Runs one task, then exits. All Docker commands live here. Destructive steps ask first.
# Secrets come from Infisical: the environment "dev" for this computer, "prod" for the server.
set -u

cd "$(dirname "$0")/../api"

export INFISICAL_ENV=dev

confirm() {
  local answer
  read -r -p "$1 [y/N] " answer
  [[ "$answer" == [yY] ]]
}

compose_file=docker-compose.local.yml

# Runs docker compose with the variables from Infisical.
compose() {
  infisical run --env="$INFISICAL_ENV" --silent --log-level=warn -- \
    docker compose -f "$compose_file" "$@"
}

# Points the compose commands at the server with the SSH name $1, with its secrets.
use_server() {
  export INFISICAL_ENV=prod
  compose_file=docker-compose.yml
  export DOCKER_HOST="ssh://$1"
}

# Builds and starts everything on the server, over SSH. Stops at the first step that fails, so without a backup and the migrations the old version keeps running.
deploy() {
  local server
  read -r -p "SSH name of the server: " server
  [ -n "$server" ] || { echo "Cancelled."; return 0; }
  use_server "$server"
  confirm "This backs up the database on '$server', applies the migrations and starts the code of this folder, with the secrets of '$INFISICAL_ENV'. Continue?" || return 0
  compose build &&
    compose up -d --wait postgres redis &&
    compose run --rm backup backup &&
    compose run --rm api node dist/apply-migrations.js &&
    compose up -d --wait --remove-orphans
}

# Blocks or unblocks one account, as $1 says ("block" or "unblock").
set_blocked() {
  local command=$1 email server
  read -r -p "Email of the account: " email
  [ -n "$email" ] || { echo "Cancelled."; return 0; }
  read -r -p "SSH name of the server (empty for this computer): " server
  if [ "$command" = block ]; then
    confirm "The phones of '$email' erase the data of the account, unsent changes included. Continue?" || return 0
  fi
  if [ -n "$server" ]; then
    use_server "$server"
    compose run --rm api node dist/block-user.js "$command" "$email"
  else
    pnpm run block-user "$command" "$email"
  fi
}

# The name must be typed, so a reset cannot be confirmed by habit.
read_database_name() {
  read -r -p "Type the database name to confirm: " database_name
  [ -n "$database_name" ]
}

generate_migration() {
  local migration_name
  read -r -p "Migration name (optional, for example add_actions): " migration_name
  if [ -n "$migration_name" ]; then
    pnpm run migration:generate --name "$migration_name"
  else
    pnpm run migration:generate
  fi
}

drop_schema() {
  confirm "This deletes ALL tables and data in '$INFISICAL_ENV'. Continue?" || return 0
  read_database_name || { echo "Cancelled."; return 0; }
  pnpm run db:drop --confirm-drop "$database_name"
}

reset_database() {
  confirm "Reset drops ALL data in '$INFISICAL_ENV', then applies every migration. Continue?" || return 0
  read_database_name || { echo "Cancelled."; return 0; }
  pnpm run db:drop --confirm-drop "$database_name" && pnpm run migration:apply
}

options=(
  "Start Docker services (Postgres, Redis)"
  "Stop Docker services"
  "Docker status"
  "Docker logs"
  "Generate migration"
  "Apply migrations"
  "Open Drizzle Studio"
  "Reset database (drop all, then apply)"
  "Drop all tables"
  "Deploy to the server"
  "Block a user"
  "Unblock a user"
  "Quit"
)

PS3=$'\nChoose a task: '
select option in "${options[@]}"; do
  case "$option" in
    "Start Docker services (Postgres, Redis)") compose up -d --wait ;;
    "Stop Docker services") compose down ;;
    "Docker status") compose ps ;;
    "Docker logs") compose logs --tail=100 ;;
    "Generate migration") generate_migration ;;
    "Apply migrations") pnpm run migration:apply ;;
    "Open Drizzle Studio") pnpm run db:studio ;;
    "Reset database (drop all, then apply)") reset_database ;;
    "Drop all tables") drop_schema ;;
    "Deploy to the server") deploy ;;
    "Block a user") set_blocked block ;;
    "Unblock a user") set_blocked unblock ;;
    "Quit") ;;
    *) echo "Pick a number from the list."; continue ;;
  esac
  break
done
