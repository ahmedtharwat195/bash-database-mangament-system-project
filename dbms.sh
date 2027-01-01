#!/bin/bash

cd "$(dirname "$0")" || exit
DB_DIR="databases"
mkdir -p "$DB_DIR"

if [[ $1 == --gui ]]; then
    out=$(mktemp)
    trap 'rm -f "$out"' EXIT
    exec >> "$out"

    read() {
        local answer
        answer=$(zenity --entry --title="DBMS" --width=500 \
            --text="$(cat "$out")"$'\n\n'"$3") || exit
        printf -v "$4" '%s' "$answer"
        : > "$out"
    }
fi

valid_name() {
    [[ $1 =~ ^[a-zA-Z][a-zA-Z0-9_]*$ ]]
}

valid_value() {
    if [[ $1 == int ]]; then
        [[ $2 =~ ^[0-9]+$ ]]
    else
        [[ -n $2 && $2 != *,* ]]
    fi
}

choose_table() {
    read -r -p "Table name: " table
    meta="$DB_DIR/$db/$table.meta"
    data="$DB_DIR/$db/$table.csv"

    if ! valid_name "$table" || [ ! -f "$meta" ]; then
        echo "Table not found"
        return 1
    fi

    names=($(cut -d: -f1 "$meta"))
    types=($(cut -d: -f2 "$meta"))
    count=${#names[@]}
}

create_table() {
    read -r -p "Table name: " table
    meta="$DB_DIR/$db/$table.meta"

    if ! valid_name "$table"; then
        echo "Invalid name"
        return
    fi

    read -r -p "Number of columns: " count

    columns=""
    for ((i=0; i<count; i++)); do
        read -r -p "Column name: " name
        read -r -p "Type (int/string): " type

        if [[ $type != int && $type != string ]]; then
            echo "Invalid type"
            return
        fi

        columns+=" $name:$type"
    done

    printf '%s\n' $columns > "$meta"
    touch "$DB_DIR/$db/$table.csv"
    echo "Table created"
}

insert_row() {
    choose_table || return
    row=""

    for ((i=0; i<count; i++)); do
        read -r -p "${names[i]}: " value

        if ! valid_value "${types[i]}" "$value"; then
            echo "Invalid value"
            return
        fi

        if ((i == 0)) && cut -d, -f1 "$data" | grep -qxF -- "$value"; then
            echo "Primary key already exists"
            return
        fi

        row+="$value,"
    done

    echo "${row%,}" >> "$data"
    echo "Row inserted"
}

select_rows() {
    choose_table || return

    read -r -p "Primary key (Enter for all): " key

    cut -d: -f1 "$meta" | paste -sd,

    awk -F, -v k="$key" 'k == "" || $1 == k' "$data" |
    awk -F, '{for(i=1; i<=NF; i++) printf "%s | ", $i; print ""}'
}

delete_row() {
    choose_table || return

    read -r -p "${names[0]} to delete: " key

    awk -F, -v k="$key" '$1 != k' "$data" > "$data.tmp"

    mv "$data.tmp" "$data"

    echo "Row deleted"
}

update_row() {
    choose_table || return
    read -r -p "${names[0]} to update: " key

    echo "Columns: ${names[*]}"
    read -r -p "Column number: " col

    if ! [[ $col =~ ^[1-9][0-9]*$ ]] || ((col > count)); then
        echo "Invalid column"
        return
    fi

    read -r -p "New value: " value

    if ! valid_value "${types[col-1]}" "$value"; then
        echo "Invalid value"
        return
    fi

    if ((col == 1)) && [[ $value != "$key" ]] &&
       cut -d, -f1 "$data" | grep -qxF -- "$value"; then
        echo "Primary key already exists"
        return
    fi

    awk -F, -v OFS=, -v k="$key" -v c="$col" -v v="$value" \
        '$1"" == k"" {$c = v} {print}' "$data" > "$data.tmp"
    mv "$data.tmp" "$data"
    echo "Row updated"
}

table_menu() {
    while true; do
        echo
        echo "===== $db ====="
        echo "1) Create Table   2) List Tables   3) Drop Table   4) Insert Row"
        echo "5) Select Rows    6) Delete Row    7) Update Row   8) Back"
        read -r -p "Choice: " choice || exit

        case $choice in
            1) create_table ;;
            2) ls "$DB_DIR/$db" | grep '\.meta$' | sed 's/\.meta$//' ;;
            3) choose_table && rm "$meta" "$data" && echo "Table deleted" ;;
            4) insert_row ;;
            5) select_rows ;;
            6) delete_row ;;
            7) update_row ;;
            8) break ;;
            *) echo "Invalid choice" ;;
        esac
    done
}

while true; do
    echo
    echo "===== Main Menu ====="
    echo "1) Create Database   2) List Databases   3) Connect Database"
    echo "4) Drop Database     5) Exit"
    read -r -p "Choice: " choice || exit

    case $choice in
        2) ls "$DB_DIR" ;;
        5) exit ;;
        1|3|4)
            read -r -p "Database name: " db

            if ! valid_name "$db"; then
                echo "Invalid name"
            elif [ "$choice" = 1 ]; then
                mkdir "$DB_DIR/$db" && echo "Database created"
            elif [ ! -d "$DB_DIR/$db" ]; then
                echo "Database not found"
            elif [ "$choice" = 3 ]; then
                table_menu
            else
                rm -r "$DB_DIR/$db" && echo "Database deleted"
            fi
            ;;
        *) echo "Invalid choice" ;;
    esac
done
