-- stg_deel_public__etl_jobs.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as etl_job_id,
        creator_id,

        -- Strings
        status,
        input,
        preset,

        -- Timestamps
        created_at,
        updated_at,

        -- Semi-structured data
        config,
        headers,
        error,
        params

    from {{ source('deel_public', 'etl_jobs') }}
    where
        _fivetran_deleted = false
)

select *
from final
