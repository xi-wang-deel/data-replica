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
        iff(u.is_active = false, true, false) as is_user_account_deactivated,
        u._fivetran_synced
    from
        {{ source('jira', 'user') }} as u
        left join {{ source('api', 'jira_users') }} as g
            on u.id = g.account_id
)

select *
from final
