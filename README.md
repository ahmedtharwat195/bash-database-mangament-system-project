# bash-database-mangament-system-project

A small file-based database system written in Bash, with terminal and Zenity modes.

## Usage

```bash
bash dbms.sh          # terminal
bash dbms.sh --gui    # GUI (requires zenity)
```

Choose options by number.

- **Main menu:** create, list, connect to or drop a database.
- **Table menu:** create, list or drop tables; insert, select, update or delete rows.

## Architecture

```
databases/
└── school/              # database = directory
    ├── students.meta    # schema: name:type per line
    └── students.csv     # data: one comma-separated row per line
```

- **Types:** `int` (digits only) or `string` (non-empty, no commas).
- **Primary key:** the first column; duplicates are rejected.
- **GUI mode:** same logic as the terminal; `read` is replaced by a Zenity dialog that also shows the previous output.

## Contributors

1. Ahmed Mohammed Tharwat
2. Abderlhman Alaa
3. Mohammed Ashraf
