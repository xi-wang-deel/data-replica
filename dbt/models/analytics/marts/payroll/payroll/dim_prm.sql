-- dim_prm.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'xxxx',
    schema = 'payroll',
    tags = ['daily']
) }}

with prm as (
    select
        deel_profile_id,
        name,
        job_title,
        start_date,
        end_date,
        iff(end_date <= current_timestamp(), true, false) as is_active_now
    from {{ ref('int_deel_employees') }}
    where is_prm
),




