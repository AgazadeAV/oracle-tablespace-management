set linesize 200
set pagesize 100

column tablespace_name format a30
column bytes_used_mb format 9999990.99
column bytes_free_mb format 9999990.99
column largest_mb format 9999990.99
column percent_used format 9990.99

select
    df.tablespace_name,
    round(df.total_bytes / 1024 / 1024, 2) as bytes_used_mb,
    round(fs.free_bytes / 1024 / 1024, 2) as bytes_free_mb,
    round(fs.largest_free / 1024 / 1024, 2) as largest_mb,
    round(((df.total_bytes - fs.free_bytes) / df.total_bytes) * 100, 2) as percent_used
from
    (
        select  tablespace_name,
                sum(bytes) as total_bytes
        from dba_data_files
        group by tablespace_name
    ) df
join
    (
        select  tablespace_name,
                sum(bytes) as free_bytes,
                max(bytes) as largest_free
        from dba_free_space
        group by tablespace_name
    ) fs
on df.tablespace_name = fs.tablespace_name
order by percent_used desc;