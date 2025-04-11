-- stg_ashby_deel__employees

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'ashby_deel',
    tags = ['people', 'ashby']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        organization_id,
        manager_id,
        user_id,
        imported_id,
        employee_id,

        -- Strings

        -- Numerics

        -- Booleans
        is_alumni,

        -- Dates
        employment_end_date,
        employment_start_date,

        -- Timestamps
        employee_updated_at,
        employee_created_at,
        ___extracted_at

        -- Semi-structured data

        -- Other

    from {{ source('shares', 'employee') }}
)

select *
from final
