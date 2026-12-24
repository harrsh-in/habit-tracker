#!/usr/bin/env bash
# Interactive menu for project tasks: Docker (local Postgres and Redis), migrations, studio, reset.
# Runs one task, then exits. All Docker commands live here. Destructive steps ask first.
# Secrets come from the Infisical environment "prod", the only one for now. Override with INFISICAL_ENV.
set -u

cd "$(dirname "$0")/../api"

export INFISICAL_ENV="${INFISICAL_ENV:-prod}"
printf 'Using Infisical environment: %s\n' "$INFISICAL_ENV"

confirm() {
  local answer
  read -r -p "$1 [y/N] " answer
  [[ "$answer" == [yY] ]]
}

# Runs docker compose on docker-compose.local.yml with the Postgres and Redis variables from Infisical.
compose() {
  infisical run --env="$INFISICAL_ENV" --silent --log-level=warn -- \
    docker compose -f docker-compose.local.yml "$@"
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
    "Quit") ;;
    *) echo "Pick a number from the list."; continue ;;
  esac
  break
done
