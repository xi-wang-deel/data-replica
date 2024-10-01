-- data_science_test.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_DATA_SCIENCE_DB'),
    schema = 'test'
) }}

select 'test' as test_column
