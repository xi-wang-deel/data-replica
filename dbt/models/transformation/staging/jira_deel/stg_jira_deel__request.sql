-- stg_jira_deel__request.sql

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
        {{ dbt_utils.generate_surrogate_key(['issue_id', 'request_type_id']) }} as unique_key,
        issue_id,
        request_type_id,
        service_desk_id,

        -- Strings
        link,

        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        -- Semi-structured data
        _fivetran_synced

    from
        {{ source('jira', 'request') }}
)

select *
from final
