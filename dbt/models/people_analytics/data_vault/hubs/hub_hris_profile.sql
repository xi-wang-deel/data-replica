-- hub_hris_profile.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'data_vault',
    tags = ['people'],
    )
}}

with hub_hris_profile_cte as (
    select distinct
        md5(hris_employment_id) as hub_hris_profile_hk,
        hris_employment_id as hris_profile_id,
        current_timestamp() as loaded_at,
        'dim_workers_source' as record_source
    from {{ source('ddd_people', 'dim_workers_source') }}
    where
        organization_id = 'a791b0d2-a87a-4e81-89c8-36908f7bd193'
        and start_date is not null
        and hris_employment_id is not null
)

select * from hub_hris_profile_cte
