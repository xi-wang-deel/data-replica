-- stg_sentry__project_platform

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
        {{ dbt_utils.generate_surrogate_key(['project_id', 'platform']) }} as unique_key,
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
