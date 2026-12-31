# Screen drawing, messages, input, menus and validation.

# Colors
RESET=$'\e[0m'
BOLD=$'\e[1m'
RED=$'\e[31m'
GREEN=$'\e[32m'
YELLOW=$'\e[33m'
CYAN=$'\e[36m'
REVERSE=$'\e[7m'

CURRENT_DB=""    # shown in the banner
NEED_PAUSE=0     # 1 = there is something on screen to read

# Clear the screen and draw the title box
banner() {
    printf '\e[H\e[2J'
    echo "${CYAN}+------------------------------------------+"
    printf '|  %-40s|\n' "Bash DBMS"
    printf '|  %-40s|\n' "Database: ${CURRENT_DB:-none}"
    echo "+------------------------------------------+${RESET}"
}

# Banner + a heading
screen() {
    banner
    printf '\n  %s\n\n' "${BOLD}$1${RESET}"
}

# Success message
ok() {
    echo "  ${GREEN}✔ $1${RESET}"
    NEED_PAUSE=1
}

# Error message
err() {
    echo "  ${RED}✖ $1${RESET}"
    NEED_PAUSE=1
}

# Wait for Enter, so the user can read the screen
pause() {
    if [ "$NEED_PAUSE" -eq 1 ]; then
        echo
        read -r -p "  Press Enter to continue..."
        NEED_PAUSE=0
    fi
}

# Ask the user a question and print the answer
ask() {
    local answer
    read -r -p "  $1: " answer || return 1
    echo "$answer"
}

# Menu with arrow keys. Prints the chosen option.
# Returns 1 if the user presses q (back).
# Usage: choose "Title" "Option 1" "Option 2" ...
choose() {
    local title="$1"
    shift

    local options=("$@")
    local selected=0
    local key i

    while true; do
        # Draw on >&2 (the screen), so only the answer is captured
        {
            screen "$title"
            for ((i = 0; i < ${#options[@]}; i++)); do
                if [ "$i" -eq "$selected" ]; then
                    echo "  ${REVERSE}${CYAN} > ${options[i]} ${RESET}"
                else
                    echo "     ${options[i]}"
                fi
            done
            printf '\n  Up/Down: move   Enter: select   q: back\n'
        } >&2

        read -rsn1 key || return 1

        # Arrow keys send 3 characters: Esc [ A  or  Esc [ B
        if [ "$key" = $'\e' ]; then
            read -rsn2 -t 0.1 key
        fi

        case "$key" in
            "[A") selected=$(( (selected - 1 + ${#options[@]}) % ${#options[@]} )) ;;
            "[B") selected=$(( (selected + 1) % ${#options[@]} )) ;;
            "")   echo "${options[selected]}"; return 0 ;;    # Enter
            q)    return 1 ;;
        esac
    done
}

# Read comma separated lines (first line = header) and draw a table
show_table() {
    local output
    output=$(awk -F, '
        {
            rows = NR
            cols = NF
            for (i = 1; i <= NF; i++) {
                cell[NR, i] = $i
                if (length($i) > width[i]) width[i] = length($i)
            }
        }
        function line(   i, j) {
            printf "+"
            for (i = 1; i <= cols; i++) {
                for (j = 1; j <= width[i] + 2; j++) printf "-"
                printf "+"
            }
            print ""
        }
        END {
            line()
            for (r = 1; r <= rows; r++) {
                printf "|"
                for (i = 1; i <= cols; i++) printf " %-*s |", width[i], cell[r, i]
                print ""
                if (r == 1) line()
            }
            line()
            print (rows - 1) " row(s)"
        }')

    echo "$output"
    NEED_PAUSE=1
}

# Names must start with a letter, then letters, numbers or _
valid_name() {
    [[ "$1" =~ ^[A-Za-z][A-Za-z0-9_]*$ ]]
}

# Check a value against its type: valid_value "value" "int|string"
valid_value() {
    if [ "$2" = "int" ]; then
        [[ "$1" =~ ^-?[0-9]+$ ]]
    else
        # not empty, no comma (our separator), no backslash
        [[ -n "$1" && "$1" != *,* && "$1" != *\\* ]]
    fi
}