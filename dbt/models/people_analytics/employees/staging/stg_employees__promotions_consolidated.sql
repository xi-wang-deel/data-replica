-- stg_employees__promotions_consolidated

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people']
  )
}}

with final as (
    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['worker_id', 'old_job']) }} as unique_key,
        -- IDs
        worker_id,

        -- Strings
        name as preferred_name,
        old_job as old_job_title,
        new_job as new_job_title,

        -- Numerics
        _row,

        -- Booleans

        -- Dates
        effective_date,

        -- Timestamps
        inserted_at

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'promotions_consolidated') }}
)

select *
from final
