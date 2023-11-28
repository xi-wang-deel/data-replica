{{
    config(
        materialized = 'table',
        unique_key = 'daily_alert_id',
        database = env_var('SNOWFLAKE_ANALYTICS_DB'),
        tags = ['alerting_system', 'daily'],
        enabled = false
    )
}}

{% set historical_data_time_window_interval_str = '25 week' %}

with

yesterday as (
    select distinct
        date,
        date_day_name
    from {{ ref('daily_normalized_support_ticket_rates') }}
    where date = current_date() - interval '1 day'
),

previous_weeks_support_ticket_rates_for_same_day as (
    select
        date,
        root_cause_team,
        last_chat_load_root_cause,

        tickets,
        normalized_support_ticket_rate
    from {{ ref('daily_normalized_support_ticket_rates') }}
    -- Only consider the same days within the previous weeks, to approximate "apple-to-apple" comparison.
    -- Note: This is still far from perfect, as an end-of-month Friday will be very different than a "general" Friday.
    -- Also, we have no idea of observed holidays, which can vary by region/state/culture/etc...
    where date_day_name = (select date_day_name from yesterday)
    and date >= current_date() - interval '{{ historical_data_time_window_interval_str }}'
),

support_ticket_rates_yesterday as (
    select
        date,
        root_cause_team,
        last_chat_load_root_cause,

        sum(tickets) as total_tickets_yesterday,
        avg(normalized_support_ticket_rate) as support_ticket_rate_yesterday
    from previous_weeks_support_ticket_rates_for_same_day
    where date = current_date() - interval '1 day' -- Filter for yesterday only
    group by 1, 2, 3
),

average_support_ticket_rates_previous_24_weeks as (
    select
        root_cause_team,
        last_chat_load_root_cause,

        sum(tickets) as total_tickets_24_weeks,
        avg(normalized_support_ticket_rate) as average_support_ticket_rate_24_weeks,
        count(*) as weeks_covered_by_root_cause -- For how many previous weeks has tickets with this root cause
    from previous_weeks_support_ticket_rates_for_same_day
    -- Filter for previous days within the week, like yesterday, except yesterday.
    where date != current_date() - interval '1 day'
    group by 1, 2
),

average_support_ticket_rates_previous_4_weeks as (
    select
        root_cause_team,
        last_chat_load_root_cause,

        avg(normalized_support_ticket_rate) as average_support_ticket_rate_4_weeks
    from previous_weeks_support_ticket_rates_for_same_day
    -- Filter for previous days within the week, like yesterday, except yesterday.
    where date != current_date() - interval '1 day'
    and date >= current_date() - interval '5 week'
    group by 1, 2
),

average_support_ticket_rates_previous_12_weeks as (
    select
        root_cause_team,
        last_chat_load_root_cause,

        avg(normalized_support_ticket_rate) as average_support_ticket_rate_12_weeks
    from previous_weeks_support_ticket_rates_for_same_day
    -- Filter for previous days within the week, like yesterday, except yesterday.
    where date != current_date() - interval '1 day'
    and date >= current_date() - interval '13 week'
    group by 1, 2
),

daily_alerts as (
    select
        {{ dbt_utils.generate_surrogate_key(['support_ticket_rates_yesterday.date',
                                    'support_ticket_rates_yesterday.root_cause_team',
                                    'support_ticket_rates_yesterday.last_chat_load_root_cause']) }} as daily_alert_id,

        support_ticket_rates_yesterday.date,
        support_ticket_rates_yesterday.root_cause_team,
        support_ticket_rates_yesterday.last_chat_load_root_cause,

        support_ticket_rates_yesterday.total_tickets_yesterday,
        support_ticket_rates_yesterday.support_ticket_rate_yesterday,

        -- Historical numbers
        -- Previous 4 weeks
        average_support_ticket_rates_previous_4_weeks.average_support_ticket_rate_4_weeks,

        -- Previous 12 weeks
        average_support_ticket_rates_previous_12_weeks.average_support_ticket_rate_12_weeks,

        -- Previous 24 weeks
        average_support_ticket_rates_previous_24_weeks.average_support_ticket_rate_24_weeks,
        average_support_ticket_rates_previous_24_weeks.total_tickets_24_weeks,
        average_support_ticket_rates_previous_24_weeks.weeks_covered_by_root_cause

    from support_ticket_rates_yesterday
    join average_support_ticket_rates_previous_24_weeks
        on support_ticket_rates_yesterday.last_chat_load_root_cause = average_support_ticket_rates_previous_24_weeks.last_chat_load_root_cause
        and support_ticket_rates_yesterday.root_cause_team = average_support_ticket_rates_previous_24_weeks.root_cause_team
    left join average_support_ticket_rates_previous_12_weeks
        on support_ticket_rates_yesterday.last_chat_load_root_cause = average_support_ticket_rates_previous_12_weeks.last_chat_load_root_cause
        and support_ticket_rates_yesterday.root_cause_team = average_support_ticket_rates_previous_12_weeks.root_cause_team
    left join average_support_ticket_rates_previous_4_weeks
        on support_ticket_rates_yesterday.last_chat_load_root_cause = average_support_ticket_rates_previous_4_weeks.last_chat_load_root_cause
        and support_ticket_rates_yesterday.root_cause_team = average_support_ticket_rates_previous_4_weeks.root_cause_team
)

select * from daily_alerts
