-- stg_sentry__project_built_in_symbol_source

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
        source as project_built_in_symbol_source,

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('sentry', 'project_built_in_symbol_source') }}
    where _fivetran_deleted = false
)

select *
from final
