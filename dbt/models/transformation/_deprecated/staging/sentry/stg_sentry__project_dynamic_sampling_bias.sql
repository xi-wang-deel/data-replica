-- stg_sentry__project_dynamic_sampling_bias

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
        id as project_dynamic_sampling_bias_id,

        -- Strings

        -- Numerics

        -- Booleans
        active as is_active,
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('sentry', 'project_dynamic_sampling_bias') }}
    where _fivetran_deleted = false
)

select *
from final
