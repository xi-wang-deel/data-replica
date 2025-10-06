**Snowflake Cleanup DAG**

DAG is used for Snowflake Obsolete Objects Cleanup/Backup and has following functions when triggered:

1. Snapshot of all Snowflake Objects Daily
2. Parse and Snapshot dbt manifest daily
3. Backup all Obsolete tables/views that are in SF but removed from dbt and add a Time To Live(TTL) for those backup objects
4. Check Backup tables and delete all tables whose TTL has expired
5. Following are the params for this DAG
- cleanup_dbs : list[str] : list of databases that you want to run the cleanup job for
- backup_tables_ttl (days): int : Time To Live in Days for Tables that will be backed up. Default is 30 Days
- make_permanent_backup : Bool : If True, This will ignore TTL and create a backup of Obsolete object without a TTL
