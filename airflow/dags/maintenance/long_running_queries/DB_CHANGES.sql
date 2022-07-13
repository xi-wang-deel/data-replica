create or replace function RAW.PUBLIC.LONG_QUERIES_FUNC(time_in_seconds_negative number)
    returns table (query_id char, user_name varchar,warehouse_name varchar, total_elasped_time_in_seconds varchar)
as
'select query_id,
        user_name,
        warehouse_name,
        datediff(second, start_time, current_timestamp)::varchar as total_elasped_time_in_seconds
 from
     table (SNOWFLAKE.INFORMATION_SCHEMA.QUERY_HISTORY_BY_WAREHOUSE(
             WAREHOUSE_NAME => ''TRANSFORMING'',
             END_TIME_RANGE_START => dateadd(second, time_in_seconds_negative, current_timestamp)))
 where EXECUTION_STATUS = ''RUNNING''
   and start_time < dateadd(second, time_in_seconds_negative, current_timestamp())';



-- GRANT MONITOR ON WAREHOUSE "AIRFLOW" to role "TRANSFORMER";
-- GRANT MONITOR ON WAREHOUSE "TRANSFORMING" to role "TRANSFORMER";