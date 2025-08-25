-- stg_sentry__project_feature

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
        {{ dbt_utils.generate_surrogate_key(['project_id', 'feature']) }} as pk,

        -- IDs
        project_id,

        -- Strings
        feature,

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('sentry', 'project_feature') }}
    where _fivetran_deleted = false
)

select *
from final
