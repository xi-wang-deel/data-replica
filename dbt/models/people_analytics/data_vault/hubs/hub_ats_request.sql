-- hub_ats_request.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'data_vault',
    tags = ['people'],
    )
}}

with hub_ats_request_cte as (
    select distinct
        md5(ats_request_number) as hub_ats_request_hk,
        ats_request_number as ats_request_number,
        current_timestamp() as loaded_at,
        'dim_deel_employees_hris_cleaned' as record_source
    from {{ ref('dim_deel_employees_hris_cleaned') }}
    where ats_request_number is not null
)

select * from hub_ats_request_cte
