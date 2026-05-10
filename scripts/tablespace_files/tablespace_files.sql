set linesize 250
set pagesize 100

column tablespace_name format a30
column file_name format a50
column autoextensible format a15
column size_mb format 9999990
column max_mb format 9999990

select
    tablespace_name,
    file_name,
    autoextensible,
    round(bytes / 1024 / 1024, 2) as size_mb,
    round(maxbytes / 1024 / 1024, 2) as max_mb
from
    dba_data_files
order by tablespace_name;