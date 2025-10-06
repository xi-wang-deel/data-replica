-- stg_jira_deel__service

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with final as (
    select
        -- IDs
        id as service_desk_id,

        -- Strings
        name,

        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data


    from
        {{ source('jira', 'service') }}
)

select *
from final
