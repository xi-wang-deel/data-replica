-- stg_employees__promotions

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people'],
    enabled = false
  )
}}

with final as (
    select
        -- Primary Key
        worker_id,
        -- IDs

        -- Strings
        worker_name,
        worker_status,
        old_job_title,
        new_job_title,
        job_level,
        move_type,
        time_in_role_bucket,
        acquired_org,
        promotion_eligibility,

        -- Numerics
        _row,
        days_at_company::int as days_at_company,
        months_at_company::int as months_at_company,
        years_at_company::int as years_at_company,
        days_in_current_role::int as days_in_current_role,
        months_in_current_role::int as months_in_current_role,

        -- Booleans

        -- Dates
        hire_date::date as hire_date,
        effective_date::date as effective_date,

        -- Timestamps
        inserted_at

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'promotions') }}
)

select *
from final
order by worker_id
