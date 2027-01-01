# bash-database-mangament-system-project

A small file-based database system written in Bash, with terminal and Zenity modes.

## Usage

```bash
bash dbms.sh          # terminal
bash dbms.sh --gui    # GUI (requires zenity)
```
<img width="1033" height="699" alt="image" src="https://github.com/user-attachments/assets/4b6ec7d5-8234-4271-95d5-7d4ba98ed09d" />
<img width="944" height="333" alt="image" src="https://github.com/user-attachments/assets/2f81a1d1-29d9-4421-a1d1-67221aae6df2" />
<img width="517" height="333" alt="image" src="https://github.com/user-attachments/assets/c2b3da92-b389-4489-a1e6-dd6104ad1bce" />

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
