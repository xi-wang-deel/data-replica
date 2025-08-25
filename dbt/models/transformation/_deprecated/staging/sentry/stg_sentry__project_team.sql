-- stg_sentry__project_team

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
        {{ dbt_utils.generate_surrogate_key(['project_id', 'team_id']) }} as pk,

        -- IDs
        project_id,
        team_id,

        -- Strings

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

        -- Other

    from {{ source('sentry', 'project_team') }}
    where _fivetran_deleted = false
)

select *
from final
