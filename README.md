# Oracle Tablespace Expansion Manual

The archive containing all required scripts can be downloaded here:

[Download scripts ZIP](./scripts/oracle-tablespace-management.zip)

## Disclaimer

The procedure described in this document is **not the only possible way** to increase the size of an Oracle tablespace.

Tablespaces can be extended in multiple ways, for example:

*   via **SQL Developer GUI**
*   by **resizing existing datafiles**
*   by **adding new datafiles using SQL**
*   or using other DBA-approved methods

The approach described here is **one of several valid options** and reflects a method that the author personally prefers and regularly uses in practice.  
If you are more comfortable using a different method, you are free to use the approach that best fits your experience, internal standards, or operational requirements.

This document is intended as **guidance**, not as a mandatory instruction.  
Always apply engineering judgment, follow your internal procedures, and consider the specific environment before making changes in production.

***

## Introduction

This document describes a step-by-step procedure for identifying Oracle tablespaces that are close to reaching their maximum capacity and safely increasing their size by adding new datafiles.

Proactive tablespace monitoring and extension help prevent space-related errors such as **ORA‑01653** and ensure stable database operation.

***

## Step 1. Checking Tablespace Utilization

The first step is to identify which tablespaces are close to reaching their maximum capacity.

To do this, run the script [tablespace_check.cmd](./scripts/tablespace_check/tablespace_check.cmd) on the Opera server.

After executing the script, a **Command Prompt** window will open and display output similar to the example below.

![Screenshot](./screenshots/screenshot_01_tablespace_check_output.png)

***

## Step 2. Understanding the Script Output

The script reports current Oracle tablespace utilization by summarizing total allocated datafile size and available free space within each tablespace.

### Output Columns Description

*   **TABLESPACE\_NAME**  
    Name of the tablespace.

*   **BYTES\_USED\_MB**  
    Total size of the tablespace in megabytes (MB).

*   **BYTES\_FREE\_MB**  
    Available free space inside the tablespace in MB.

*   **LARGEST\_MB**  
    Size of the largest contiguous free extent available in the tablespace (MB).

*   **PERCENT\_USED**  
    Percentage of used space in the tablespace.

***

## Step 3. Analyzing Tablespace Usage

After the script finishes, analyze the output displayed in the command line.

The primary column to focus on is **PERCENT\_USED**.

*   Tablespaces with the **highest utilization appear at the top** of the output.
*   This makes it easy to quickly identify the most critical tablespaces.

In general:

*   Tablespaces with **usage above 85–90%** should be closely monitored.
*   Tablespaces exceeding **90–95%** are should be considered for expansion.

Additionally, you may manually review the **BYTES\_USED\_MB** and **BYTES\_FREE\_MB** columns to better understand the remaining capacity and independently assess how critical the situation is.

Based on this analysis, decide which tablespaces should be expanded.

***

## Step 4. Checking Tablespace Datafiles

Once the target tablespaces are identified, run the second script [tablespace_files.cmd](./scripts/tablespace_files/tablespace_files.cmd).

This script displays:

*   the number of datafiles for each tablespace
*   the full filesystem path to each datafile

![Screenshot](./screenshots/screenshot_02_tablespace_files_output.png)

1.  Identify how many datafiles already exist.
2.  Verify that the file paths shown by the script match the actual files in the filesystem.
3.  Note the name of the **last datafile** for that tablespace — it will be used as a reference.

***

## Step 5. Adding a New Datafile

Next, open **SQL Developer**, connect to the database as **sys**, and open a SQL Worksheet.

Use the following SQL template to add a new datafile:

```sql
ALTER TABLESPACE <TABLESPACE_NAME>
ADD DATAFILE '<FILE_NAME>'
SIZE <FILE_SIZE>;
```

### What needs to be modified:

*   **`<TABLESPACE_NAME>`** — the tablespace you are extending
*   **`<FILE_NAME>`** — the full path and name of the new datafile  
    (usually created by taking the last existing datafile name and incrementing its number)
*   **`<FILE_SIZE>`** — desired size of the new file  
    (commonly 8G or 12G; 8G is often a practical default)

### Example

Expanding the `FINDATA` tablespace by 8 GB:

```sql
ALTER TABLESPACE FINDATA
ADD DATAFILE 'D:\ORACLE\ORADATA\OPERA\FINDATA03.DBF'
SIZE 8G;
```

Execute the statement by selecting the query and clicking the green **Run** button.

If successful, SQL Developer will return the following message:

```
TABLESPACE FINDATA altered.
```

![Screenshot](./screenshots/screenshot_03_add_datafile_success.png)

***

## Step 6. Verifying File Creation

After the SQL statement completes successfully:

1.  Navigate to the directory where the file was created, for example:
        D:\ORACLE\ORADATA\OPERA
2.  Verify that the new datafile (e.g. `FINDATA03.DBF`) exists.

![Screenshot](./screenshots/screenshot_04_filesystem_check.png)

***

## Step 7. Final Verification

Re-run both scripts:

*   [tablespace_check.cmd](./scripts/tablespace_check/tablespace_check.cmd)
*   [tablespace_files.cmd](./scripts/tablespace_files/tablespace_files.cmd)

Compare the new output with the previous results to confirm that:

*   the tablespace size has increased
*   the usage percentage has dropped
*   the new datafile is listed

![Screenshot](./screenshots/screenshot_05_tablespace_check_after.png)
![Screenshot](./screenshots/screenshot_06_tablespace_files_after.png)

Once verified, the tablespace extension can be considered complete.

***

## Optional: Enabling AUTOEXTEND

By default, a newly added datafile is **not autoextensible**.

If automatic file growth is required, the datafile can be created with `AUTOEXTEND` enabled:

```sql
ALTER TABLESPACE FINDATA
ADD DATAFILE 'D:\ORACLE\ORADATA\OPERA\FINDATA03.DBF'
SIZE 8G
AUTOEXTEND ON
NEXT 512M
MAXSIZE UNLIMITED;
```

### Explanation:

*   **SIZE 8G** — initial file size
*   **AUTOEXTEND ON** — enables automatic growth
*   **NEXT 512M** — file grows by 512 MB increments
*   **MAXSIZE UNLIMITED** — no growth limit

To set a limit, for example **32 GB**:

```sql
MAXSIZE 32G;
```

### Enabling AUTOEXTEND for an existing datafile

```sql
ALTER DATABASE DATAFILE
'D:\ORACLE\ORADATA\OPERA\FINDATA03.DBF'
AUTOEXTEND ON
NEXT 512M
MAXSIZE UNLIMITED;
```

***

## Final Notes

*   Always ensure sufficient free disk space before adding datafiles.
*   Prefer controlled growth over emergency extensions.
*   SYSTEM and other critical tablespaces should be monitored especially closely.
*   When in doubt, consult internal DBA guidelines or senior team members.
