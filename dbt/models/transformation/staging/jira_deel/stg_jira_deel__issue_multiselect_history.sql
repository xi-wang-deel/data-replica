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
        lower(field_id) as field_id, -- using lower alters value 'fixVersions'
        issue_id,
        {{ dbt_utils.generate_surrogate_key(['field_id', 'issue_id', 'time', 'value']) }} as unique_key,
        time,
        _fivetran_id,
        value,
        is_active,
        author_id,
        _fivetran_synced
    from
        {{ source('jira', 'issue_multiselect_history') }}
)

select *
from final
