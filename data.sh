# They use pick_table from table.sh

# Is this primary key already in the table?
key_exists() {
    cut -d, -f1 "$DB/$TABLE.csv" | grep -Fxq -- "$1"
}

# Ask for a primary key and check that it exists. Result in KEY
ask_key() {
    KEY=$(ask "Enter ${NAMES[0]} (Primary Key)") || return 1

    if ! key_exists "$KEY"; then
        err "Row not found"
        return 1
    fi
}

# Choose a column from a menu. Result in COLUMN (1 = first column)
pick_column() {
    local chosen i
    chosen=$(choose "$1" "${NAMES[@]}") || return 1

    for ((i = 0; i < ${#NAMES[@]}; i++)); do
        if [ "${NAMES[i]}" = "$chosen" ]; then
            COLUMN=$((i + 1))
            return 0
        fi
    done
    return 1
}

insert_row() {
    local i value row=""
    pick_table "Insert into which table?" || return
    screen "Insert into $TABLE"

    for ((i = 0; i < ${#NAMES[@]}; i++)); do
        # Ask again until the value is good
        while true; do
            value=$(ask "${NAMES[i]} (${TYPES[i]})") || return

            if ! valid_value "$value" "${TYPES[i]}"; then
                err "Invalid ${TYPES[i]} value"
            elif [ "$i" -eq 0 ] && key_exists "$value"; then
                err "Primary key already exists"
            else
                break
            fi
        done

        if [ "$i" -eq 0 ]; then
            row="$value"
        else
            row="$row,$value"
        fi
    done

    echo "$row" >> "$DB/$TABLE.csv"
    ok "Row inserted"
}

select_rows() {
    local option header value
    pick_table "Select from which table?" || return
    header=$(sed -n '3p' "$DB/$TABLE.meta")

    option=$(choose "Select" "All rows" "Search by column") || return

    case "$option" in
        "All rows")
            screen "Table: $TABLE"
            show_table < <(echo "$header"; cat "$DB/$TABLE.csv")
            ;;
        "Search by column")
            pick_column "Search in which column?" || return
            screen "Search in $TABLE"
            value=$(ask "Value to find") || return
            # $col is the chosen column; "" makes awk compare as text
            show_table < <(echo "$header"
                awk -F, -v col="$COLUMN" -v val="$value" '($col "") == val' "$DB/$TABLE.csv")
            ;;
    esac
}

delete_row() {
    pick_table "Delete from which table?" || return
    screen "Delete from $TABLE"
    ask_key || return

    # Keep every row except the one with this key
    awk -F, -v key="$KEY" '($1 "") != key' "$DB/$TABLE.csv" > "$DB/$TABLE.tmp"
    mv "$DB/$TABLE.tmp" "$DB/$TABLE.csv"
    ok "Row deleted"
}

update_row() {
    local value type
    pick_table "Update which table?" || return
    screen "Update $TABLE"
    ask_key || return

    pick_column "Column to update" || return
    type=${TYPES[COLUMN - 1]}

    screen "Update $TABLE"
    value=$(ask "New value ($type)") || return
    if ! valid_value "$value" "$type"; then
        err "Invalid $type value"
        return
    fi
    if [ "$COLUMN" -eq 1 ] && [ "$value" != "$KEY" ] && key_exists "$value"; then
        err "Primary key already exists"
        return
    fi

    awk -v key="$KEY" -v col="$COLUMN" -v val="$value" \
        'BEGIN { FS = OFS = "," } ($1 "") == key { $col = val } { print }' \
        "$DB/$TABLE.csv" > "$DB/$TABLE.tmp"
    mv "$DB/$TABLE.tmp" "$DB/$TABLE.csv"
    ok "Row updated"
}