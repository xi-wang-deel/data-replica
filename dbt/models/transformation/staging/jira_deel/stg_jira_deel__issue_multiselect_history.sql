-- stg_jira_deel__issue_multiselect_history.sql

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
        {{ dbt_utils.generate_surrogate_key(['field_id', 'issue_id', 'time', 'value']) }} as unique_key,
        lower(field_id) as field_id, -- using lower alters value 'fixVersions'
        issue_id,
        author_id,
        _fivetran_id,

        -- Strings
        value,

        -- Numerics
        -- Booleans
        is_active,

        -- Dates

        -- Timestamps
        time,
        _fivetran_synced

        -- Semi-structured data

    from
        {{ source('jira', 'issue_multiselect_history') }}
)

select *
from final
