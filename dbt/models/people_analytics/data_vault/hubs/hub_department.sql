-- hub_department.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'data_vault',
    tags = ['people'],
    )
}}

with hub_department_cte as (
    select distinct
        md5(department) as hub_department_hk,
        department as department,
        current_timestamp() as loaded_at,
        'dim_deel_employees_hris_cleaned' as record_source
    from {{ ref('dim_deel_employees_hris_cleaned') }}
    where department is not null
)

select * from hub_department_cte
