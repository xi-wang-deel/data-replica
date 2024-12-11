-- data_science_test.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_DATA_SCIENCE_DB'),
    schema = 'test'
) }}

select 'test' as test_column
