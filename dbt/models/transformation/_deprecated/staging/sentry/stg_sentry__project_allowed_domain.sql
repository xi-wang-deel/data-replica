-- stg_sentry__project_allowed_domain

{{
  config(
    materialized = 'view',
    schema = 'sentry',
    tags = ['daily'],
    enabled = false
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        project_id,

        -- Strings
        allowed_domain,

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('sentry', 'project_allowed_domain') }}
    where _fivetran_deleted = false
)

select *
from final
