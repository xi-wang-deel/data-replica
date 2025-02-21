-- alert_data_payroll_on_call_schedule.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

with final as (
    select
        '<@' || slack_user_id || '>' as assignee,
        '<!subteam^S058869LEKE|data-team-payroll>' as slack_group_id,
        max(week_start_date) as week_start_date,
        max(week_end_date) as week_end_date
    from {{ ref('data_payroll_oncall_schedule') }} --seed file
    where date_trunc(week, week_start_date) = date_trunc(week, current_date)
    group by 1, 2
)

select
    'Hey all, for the week of `' || week_start_date || ' - ' || week_end_date || '` the on-call data person is `' || assignee || '` . '
    || 'In case the on-call person is outside working hours or the request is urgent, tag the entire data team `' || slack_group_id || '` ' as message

from final
