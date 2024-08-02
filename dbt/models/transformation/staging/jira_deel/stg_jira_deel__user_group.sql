-- stg_jira_deel__user_group.sql

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with final as (
    select
        user_id,
        group_name,
        {{ dbt_utils.generate_surrogate_key(['user_id', 'group_name']) }} as unique_key,
        _fivetran_synced
    from
        {{ source('jira', 'user_group') }}
)

select *
from final
