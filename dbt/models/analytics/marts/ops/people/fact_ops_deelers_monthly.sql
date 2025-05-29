-- fact_ops_deelers_monthly.sql

{{
  config(
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    schema = 'ops',
    tags = ['daily']
  )
}}
/*
    This model creates a version of fact_ops_deeler_headcount in the ops schema so that its accessible to a wider audience, as it doesn't contain sensitive information.
 */
with final as (
    select
        -- Primary key
        unique_key,

        -- IDs
        worker_id,

        -- Strings
        preferred_name,
        work_email,
        department_top_level,
        ops_department,
        department_tier_2,
        department_tier_3,
        department_tier_4,
        contract_country,
        simplified_job_title,
        job_title,

        -- Dates
        base_month,

        -- Booleans
        was_active_first_day_of_month

    from {{ ref('fact_ops_deeler_headcount') }}
    where department_top_level = 'COGS'
)

select *
from final
