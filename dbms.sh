#!/bin/bash
# Main file (Member 1). Run:  ./dbms.sh

# Go to the script's folder, so all paths can be relative
cd "$(dirname "$0")" || exit 1

source ./common.sh
source ./database.sh
source ./table.sh
source ./data.sh

mkdir -p Databases

while true; do
    option=$(choose "Main Menu" "Create Database" "List Databases" \
        "Connect To Database" "Drop Database" "Exit") || break

    case "$option" in
        "Create Database")     create_database ;;
        "List Databases")      list_databases ;;
        "Connect To Database") connect_database ;;
        "Drop Database")       drop_database ;;
        "Exit")                break ;;
    esac
    pause
done
echo "Bye!"