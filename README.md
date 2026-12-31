**Bash DBMS**

A simple database system written in Bash. Databases are folders, tables are files.

**How to run**

chmod +x dbms.sh  
   
 ./dbms.sh          # terminal version (arrow keys, Enter, q = back)

**Team work (3 members)**

|  |  |  |  |
| - | - | - | - |
| **Member** | **Files** | **Job** | **Bash topics to learn** |
| Ahmed | dbms.sh, database.sh | Main menu; create, list, connect, drop database | while, case, mkdir, ls, rm |
| Abdelrahman | table.sh | Create, list, drop table; meta-data | for, arrays, sed, files |
| Mohamed | data.sh | Insert, select, delete, update rows | awk, grep, cut, pipes |
| All | common.sh, README.md | Messages, input, menus, validation | functions, regex, read |

 

**Order of work**

1. All together: read and agree on common.sh and the file format below.
2. Ahmed builds the menus and database functions.
3. Abdelrahman builds the table functions.
4. Mohamed builds the row functions (create test table files by hand to start early).
5. All together: test everything, then explain your part to the other two.

**Sharing code with Git**

One member creates a GitHub repository with common.sh and adds the others.

git clone  
   
 git checkout -b my-part        # work on your own branch  
   
 git add table.sh               # add your own file(s)  
   
 git commit -m "Add table functions"  
   
 git push -u origin my-part     # then open a Pull Request

**File format**

Databases/shop/items.meta      Databases/shop/items.csv  
   
 items          <- table name   1,apple,5  
   
 3              <- columns      2,green pear,7  
   
 id,name,qty    <- names  
   
 int,string,int <- types

**Rules**

- Names start with a letter, then letters, numbers or \_
- int = whole numbers, negative allowed (no decimals)
- string = not empty, no comma, no backslash
- The first column is the Primary Key and must be unique

**Test checklist**

- Create the same database twice
- Insert a duplicate primary key
- Type letters in an int column
- Select, update and delete a row
- Drop a table and a database
