-- alert_new_payroll_event_actions.sql

/*
    alert created to identify every week new payroll event actions
*/

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

with first_time_action as (
    select
        action,
        min(created_at::date) as first_creation_date
    from {{ ref('stg_deel_employment__payroll_event_steps') }}
    group by 1
),

final as (
    select -- adding a fake line to send the CSV even when the query returns null
        'record added just to send the csv :)' as message,
        '-' as action
    union all
    select
        'actions added this week ->' as message,
        action
    from first_time_action
    where date_trunc(week, current_date) = date_trunc(week, first_creation_date)
    union all
    select
        'actions added last week ->' as message,
        action
    from first_time_action
    where date_trunc(week, first_creation_date) = date_trunc(week, current_date) - interval '1 week'
)

select *
from final