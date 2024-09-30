-- stg_jira_deel__user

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
    where u.id not in ( -- Todo: sync with JIRA ops on users with duplicated emails
        'qm:3a25098f-81d6-44fb-846e-e71f7b3eefa8:b150aa5d-68bc-4206-a732-99dda4dd0196',
        'qm:3a25098f-81d6-44fb-846e-e71f7b3eefa8:365f626a-d642-4bce-b71d-084063a0e9e6',
        'qm:3a25098f-81d6-44fb-846e-e71f7b3eefa8:281a5769-dfa2-4697-81e4-087d6b80f699'
    )
    and coalesce(u.email, g.email) != '?'
)

select *
from final
