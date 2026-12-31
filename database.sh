# A database is a folder inside Databases/

create_database() {
    local name
    screen "Create Database"
    name=$(ask "Database name") || return

    if ! valid_name "$name"; then
        err "Invalid name. Start with a letter, then letters, numbers or _"
    elif [ -d "Databases/$name" ]; then
        err "Database already exists"
    else
        mkdir "Databases/$name" && ok "Database created"
    fi
}

# Choose a database from a menu. Result in NAME
pick_database() {
    local dir list=()

    for dir in Databases/*/; do
        [ -d "$dir" ] && list+=("$(basename "$dir")")
    done

    if [ "${#list[@]}" -eq 0 ]; then
        err "No databases yet"
        return 1
    fi

    NAME=$(choose "$1" "${list[@]}") || return 1
    [ -n "$NAME" ]
}

list_databases() {
    local dir list=""

    for dir in Databases/*/; do
        [ -d "$dir" ] && list+="$(basename "$dir")"$'\n'
    done

    screen "Databases"
    if [ -z "$list" ]; then
        err "No databases yet"
    else
        show_table < <(echo "Database"; printf '%s' "$list")
    fi
}

connect_database() {
    local option
    pick_database "Connect to which database?" || return

    CURRENT_DB="$NAME"
    DB="Databases/$NAME"    # used by table.sh and data.sh

    while true; do
        option=$(choose "Database Menu" "Create Table" "List Tables" \
            "Drop Table" "Insert into Table" "Select From Table" \
            "Delete From Table" "Update Row" "Back") || break

        case "$option" in
            "Create Table")      create_table ;;
            "List Tables")       list_tables ;;
            "Drop Table")        drop_table ;;
            "Insert into Table") insert_row ;;
            "Select From Table") select_rows ;;
            "Delete From Table") delete_row ;;
            "Update Row")        update_row ;;
            "Back")              break ;;
        esac
        pause
    done

    CURRENT_DB=""
}

drop_database() {
    local answer
    pick_database "Drop which database?" || return

    screen "Drop Database"
    answer=$(ask "Delete '$NAME' and all its tables? (y/n)") || return
    if [ "$answer" = "y" ]; then
        # ${NAME:?} stops the script if NAME is empty (safety)
        rm -r "Databases/${NAME:?}" && ok "Database dropped"
    else
        err "Cancelled"
    fi
}