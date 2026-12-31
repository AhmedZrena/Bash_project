# Each table has two files:
#   name.meta : line 1 table name, line 2 number of columns,
#               line 3 column names, line 4 column types
#   name.csv  : the rows

create_table() {
    local name count col type i
    local names="" types=""

    screen "Create Table"
    name=$(ask "Table name") || return
    if ! valid_name "$name"; then
        err "Invalid name"
        return
    fi
    if [ -f "$DB/$name.meta" ]; then
        err "Table already exists"
        return
    fi

    count=$(ask "Number of columns") || return
    if ! [[ "$count" =~ ^[1-9][0-9]*$ ]]; then
        err "Enter a number bigger than 0"
        return
    fi

    for ((i = 1; i <= count; i++)); do
        # Repeat until the column name is good
        while true; do
            screen "Create Table: $name"
            if [ "$i" -eq 1 ]; then
                col=$(ask "Name of column 1 (Primary Key)") || return
            else
                col=$(ask "Name of column $i") || return
            fi

            if ! valid_name "$col"; then
                err "Invalid name"
            elif [[ ",$names," == *",$col,"* ]]; then
                err "Column name already used"
            else
                break
            fi
            pause
        done

        type=""
        while [ -z "$type" ]; do
            type=$(choose "Type of column '$col'" "int" "string") || return
        done

        if [ "$i" -eq 1 ]; then
            names="$col"
            types="$type"
        else
            names="$names,$col"
            types="$types,$type"
        fi
    done

    printf '%s\n' "$name" "$count" "$names" "$types" > "$DB/$name.meta"
    touch "$DB/$name.csv"
    screen "Create Table"
    ok "Table created"
}

# Put the names of all tables in the array TABLES
get_tables() {
    local file
    TABLES=()
    for file in "$DB"/*.meta; do
        [ -f "$file" ] && TABLES+=("$(basename "$file" .meta)")
    done
}

list_tables() {
    local table list="Table,Columns,Rows"

    get_tables
    screen "Tables"
    if [ "${#TABLES[@]}" -eq 0 ]; then
        err "No tables yet"
        return
    fi

    for table in "${TABLES[@]}"; do
        list+=$'\n'"$table,$(sed -n '2p' "$DB/$table.meta"),$(wc -l < "$DB/$table.csv")"
    done
    show_table <<< "$list"
}

# Choose a table from a menu and load its information
# into: TABLE, NAMES (array), TYPES (array)
pick_table() {
    get_tables
    if [ "${#TABLES[@]}" -eq 0 ]; then
        err "No tables yet"
        return 1
    fi

    TABLE=$(choose "$1" "${TABLES[@]}") || return 1
    [ -n "$TABLE" ] || return 1

    IFS=, read -r -a NAMES <<< "$(sed -n '3p' "$DB/$TABLE.meta")"
    IFS=, read -r -a TYPES <<< "$(sed -n '4p' "$DB/$TABLE.meta")"
}

drop_table() {
    local answer
    pick_table "Drop which table?" || return

    screen "Drop Table"
    answer=$(ask "Delete table '$TABLE' and all its rows? (y/n)") || return
    if [ "$answer" = "y" ]; then
        # ${VAR:?} stops the script if the variable is empty (safety)
        rm "${DB:?}/${TABLE:?}.meta" "${DB:?}/${TABLE:?}.csv" && ok "Table dropped"
    else
        err "Cancelled"
    fi
}