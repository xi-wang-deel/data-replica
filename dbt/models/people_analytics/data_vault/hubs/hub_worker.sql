-- hub_worker.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'data_vault',
    tags = ['people'],
    )
}}

with hub_deel_people_cte as (
    select distinct
        md5(deel_people_id) as hub_deel_people_hk,
        deel_people_id as deel_people_id,
        current_timestamp() as loaded_at,
        'dim_workers_source' as record_source
    from {{ source('ddd_people', 'dim_workers_source') }}
    where
        organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
        and start_date is not null
        and deel_people_id is not null
)

select * from hub_deel_people_cte
