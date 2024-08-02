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
        issue_id,
        request_type_id,
        {{ dbt_utils.generate_surrogate_key(['issue_id', 'request_type_id']) }} as unique_key,
        service_desk_id,
        link,
        _fivetran_synced
    from
        {{ source('jira', 'request') }}
)

select *
from final
