-- stg_jira_deel__user

{{
  config(
    materialized = 'table',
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
    where coalesce(u.email, g.email) != '?'

    -- qualify clause to filter out duplicated emails. These duplicates seem to be appearing with ids in the form
    -- 'qm:...', whereas normal ids start with 5,6 or 7. Ordering by id asc ensures that the ids starting with numbers are selected first.
    -- Todo: sync with JIRA ops on users with duplicated emails
    qualify row_number() over (partition by coalesce(u.email, g.email) order by u.id asc) = 1
),

final_with_automation as (
    select * from final
    union all
    select
        '557058:f58131cb-b67d-43c7-b30d-6b58d40bd077' as id,
        null as locale,
        null as time_zone,
        null as email,
        'JIRA Automation' as user_name,
        null as username,
        false as is_user_account_deactivated,
        null as _fivetran_synced
)

select * from final_with_automation
