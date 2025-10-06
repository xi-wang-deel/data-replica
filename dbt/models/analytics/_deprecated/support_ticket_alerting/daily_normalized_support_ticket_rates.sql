{{
    config(
        materialized = 'table',
        unique_key = 'daily_normalized_support_ticket_rate_id',
        database = env_var('SNOWFLAKE_ANALYTICS_DB'),
        tags = ['alerting_system', 'daily'],
        enabled = false
    )
}}

with

daily_zd_support_tickets_per_root_cause as (
    select
        to_date(created_at) as date,
        last_chat_load_root_cause,
        root_cause_team,

        count(zd_support_ticket_id) as tickets
    from {{ ref('zd_support_tickets') }}
    group by 1, 2, 3
),

daily_active_profiles as (
    select
        date,

        count(distinct email) as active_profiles
    from {{ ref('daily_active_profiles') }}
    group by 1
),

daily_normalized_support_ticket_rates as (
    select
        {{ dbt_utils.generate_surrogate_key(['daily_active_profiles.date',
                                   'daily_zd_support_tickets_per_root_cause.last_chat_load_root_cause',
                                   'daily_zd_support_tickets_per_root_cause.root_cause_team']) }} as daily_normalized_support_ticket_rate_id,
        daily_active_profiles.date,
        {{ convert_to_full_dayname('daily_active_profiles.date') }} as date_day_name,
        daily_zd_support_tickets_per_root_cause.last_chat_load_root_cause,
        daily_zd_support_tickets_per_root_cause.root_cause_team,

        daily_zd_support_tickets_per_root_cause.tickets,
        daily_active_profiles.active_profiles,
        daily_zd_support_tickets_per_root_cause.tickets / daily_active_profiles.active_profiles as normalized_support_ticket_rate
    from daily_active_profiles
    left join daily_zd_support_tickets_per_root_cause
        on daily_active_profiles.date = daily_zd_support_tickets_per_root_cause.date
)

select * from daily_normalized_support_ticket_rates
