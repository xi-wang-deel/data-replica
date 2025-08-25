-- stg_sentry__project_access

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
        {{ dbt_utils.generate_surrogate_key(['project_id', 'access']) }} as pk,

        -- IDs
        project_id,

        -- Strings
        access,

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('sentry', 'project_access') }}
    where _fivetran_deleted = false
)

select *
from final
