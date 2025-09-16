-- stg_jira_deel__issue_link.sql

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
        {{ dbt_utils.generate_surrogate_key(['issue_id', 'related_issue_id', 'relationship']) }} as unique_key,
        issue_id,
        related_issue_id,

        -- Strings
        relationship,
        -- Numerics
        -- Booleans
        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data


    from
        {{ source('jira', 'issue_link') }}
)

select *
from final
