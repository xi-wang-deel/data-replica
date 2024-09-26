use backup_db.public;
create or replace procedure create_table_backup(
        db VARCHAR,
        table_schema VARCHAR,
        table_name VARCHAR
    )
    COPY GRANTS
    returns String
    language python
    runtime_version = 3.11
    packages =('snowflake-snowpark-python')
    handler = 'main' comment = 'used to create table backups'
    EXECUTE AS CALLER
    as '

    import snowflake.snowpark as snowpark
    from snowflake.snowpark.functions import col
    from datetime import datetime
    
    def main(session: snowpark.Session, db: str, table_schema: str, table_name: str):     
        import snowflake.snowpark as snowpark
    from snowflake.snowpark.functions import col
    from datetime import datetime
    
    
    def main(session: snowpark.Session, db: str, table_schema: str, table_name: str):
        """
        Generates a backup for a table.
        The new table will be created as a clone of the base table
        """
        src_table = f"{db}.{table_schema}.{table_name}"
        dest_schema = f"backup_db.{db}"
        date = datetime.utcnow().strftime("%Y%m%d")
        backup_table = f"{dest_schema}.{table_schema}__{table_name}_{date}"
        get_table_type = f"""
              select table_type,
                     is_transient
              from {db}.information_schema.tables where table_name ilike ''{table_name}''  
        """
        df = session.sql(get_table_type)
        if df.count() == 0:
            return f"BACKUP FAILED: The table {src_table} does not exist."
        res_dict = df.collect()[0].as_dict()
    
        sql = f"""CREATE OR REPLACE TRANSIENT TABLE {backup_table}"""
        sql_vw = f" AS SELECT * FROM {src_table}"
        sql_tbl = f" CLONE {src_table}"
        sql += sql_vw if res_dict["TABLE_TYPE"] == "VIEW" else sql_tbl
        df.show()
        print(sql)
        session.sql(f"CREATE SCHEMA IF NOT EXISTS {dest_schema}").collect()
        res = session.sql(sql).collect()[0].as_dict()
        return res["status"]
    ';

grant usage on procedure create_table_backup(varchar, varchar, varchar) to role developer;