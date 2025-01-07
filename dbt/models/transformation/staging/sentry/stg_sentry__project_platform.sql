-- stg_sentry__project_platform

{{
  config(
    materialized = 'view',
    schema = 'sentry',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        project_id,

        -- Strings
        platform,

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('sentry', 'project_platform') }}
    where _fivetran_deleted = false
)

select *
from final
