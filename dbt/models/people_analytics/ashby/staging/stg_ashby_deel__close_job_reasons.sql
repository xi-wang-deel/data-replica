-- stg_ashby_deel__close_job_reasons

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
        close_job_reason_id,
        imported_id,

        -- Strings
        reason_text,

        -- Numerics

        -- Booleans
        is_archived,

        -- Dates

        -- Timestamps
        close_job_reason_updated_at,
        close_job_reason_created_at

        -- Semi-structured data

        -- Other

    from {{ source('shares', 'close_job_reason') }}
)

select *
from final
