{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

with reopening_status as (
    select
        ticket_id,
        field_name,
        updated,
        user_id,
        value,
        lag(value) over (partition by ticket_id order by updated asc) as previous_status,
        lag(user_id) over (partition by ticket_id order by updated asc) as previous_user,
        lag(updated) over (partition by ticket_id order by updated asc) as previous_status_update
    from
         {{ source('zendesk_support', 'ticket_field_history') }}
    where field_name = 'status'
),

calculations as (
    select
       ticket_id,
       field_name,
       updated,
       user_id,
       value,
       previous_status,
       previous_user,
       previous_status_update,
       case
           when value = 'open' and previous_status in ('hold', 'solved', 'pending')
               and previous_user != user_id
               then 'Reopened'
           when previous_user = user_id
                then null
           else value
           end as new_status,
       case
           when value in ('hold', 'solved', 'pending') and previous_status = 'open'
               then datediff(seconds, previous_status_update, updated)
           end as time_handling
    from reopening_status
)

select
    t.ticket_id,
    t.field_name,
    t.updated,
    t.value,
    iff(t.field_name = '360026775198', t.value, null) as root_cause,
    case
        when root_cause ilike 'payments%' then 'Payments'
        when root_cause ilike 'integrations%' then 'Integrations'
        when root_cause ilike 'contractor_contracts%' then 'Contracts'
        when root_cause ilike 'eor%' then 'EOR'
        when root_cause ilike 'product%' then 'Home'
        when root_cause ilike 'account%' then 'Home'
        else 'other'
    end as root_cause_team,
    t.user_id,
    ur.name as user_name,
    ur.role as user_role,
    ca.new_status,
    ca.time_handling,
    iff(ca.time_handling is not null, ca.previous_status_update, null) as previous_status_update
from {{ source('zendesk_support', 'ticket_field_history') }} as t
    left join {{ source('zendesk_support', 'user') }} as ur
            on t.user_id = ur.id
    left join calculations as ca
            on ca.ticket_id = t.ticket_id
            and ca.field_name = t.field_name
            and ca.updated = t.updated

