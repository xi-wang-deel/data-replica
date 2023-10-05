-- stg_jira_deel__field_option.sql

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with final as (
    select
        id,
        parent_id,
        name as field_option_name,
        _fivetran_synced
    from
        {{ source('jira', 'field_option') }}
)

select *
from final
