-- hub_manager.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'data_vault',
    tags = ['people'],
    )
}}

with hub_manager_cte as (
    select distinct
        md5(manager_worker_id) as hub_manager_hk,
        manager_worker_id as manager_id,
        current_timestamp() as loaded_at,
        'dim_deel_employees_hris_cleaned' as record_source
    from {{ ref('dim_deel_employees_hris_cleaned') }}
    where manager_worker_id is not null
)

select * from hub_manager_cte
