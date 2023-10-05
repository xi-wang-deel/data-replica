-- stg_jira_deel__user.sql

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with final as (
    select
        u.id,
        u.locale,
        u.time_zone,
        coalesce(u.email, g.email) as email,
        u.name as user_name,
        u.username,
        u._fivetran_synced
    from
        {{ source('jira', 'user') }} as u
        left join {{ source('google_sheets', 'jira_users') }} as g --to retrieve missing emails bcs of JIRA default PII settings
            on u.id = g.user_id
)

select *
from final
