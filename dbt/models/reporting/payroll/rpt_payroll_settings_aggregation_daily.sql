-- rpt_payroll_settings_aggregation_daily.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'calendar_date',
    schema = 'payroll',
    tags = ['daily']
) }}

/*
    This model has the purpose to storage payroll settings metrics, including cumulative and non-cumulative metrics
        and the combination of both to create the metric 'retention' in daily and monthly basis.
    It is not possible to create cumulative and non-cumulative metrics in the same explorer without previous transformation with SQL.
    Example of cumulative metric: deactivated payroll setting. Each day only have the payroll settings deactivated in that date,
        therefore it is possible to do a sum on top of the metric
    Example of non-cumulative metric: active payroll setting. An payroll setting could be active in multiples days
        therefore it is not right doing a sum on top of the metrics
    The monthly metrics will have a value different of 0 in the last day of month or the current date
 */

with int_payroll_settings_activity_daily as (
    -- SOT for payroll settings activity
    select *
    from {{ ref('int_payroll_settings_activity_daily') }}
),

daily_payroll_setting_aggregation as (
    select
        -- calculating the daily metrics, including cumulative and non-cumulative
        calendar_date,
        coalesce(count(distinct iff(is_last_active_day = false, payroll_settings_id, null)), 0) as active_payroll_settings,
        coalesce(count(distinct iff(is_last_active_day, payroll_settings_id, null)), 0) as deactivated_payroll_settings,
        coalesce(count(distinct iff(is_first_active_day, payroll_settings_id, null)), 0) as new_payroll_settings,
        coalesce(count(distinct iff(is_first_active_day and is_last_active_day, payroll_settings_id, null)), 0) as temporary_payroll_settings
    from int_payroll_settings_activity_daily
    group by 1
),

monthly_active_payroll_settings as (
    select
        -- calculating the ACTIVE payroll settings at monthly basis, considering the settings active in the last day of the month
        calendar_date,
        coalesce(count(distinct iff(is_last_active_day = false, payroll_settings_id, null)), 0) as active_payroll_settings_monthly
    from int_payroll_settings_activity_daily
    where is_month_last_day_or_now -- last day of month or current date
    group by 1
),

monthly_temporary_payroll_settings as (
    select
        /*  calculating the TEMPORARY payroll settings at monthly basis. Cannot do a sum on top of the same metric at daily basis because it is not a cumulative metric.
            explaining: at daily basis it is counting the ID that was created and deactivated in the same day while at monthly basis it doing the same
                but considering the IDs created in the month and deactivated in the month, not necessarily in the same date.
                Doing a sum on top of the metric at daily basis will retrieve only the IDs created and deactivated in the same date for all days
                And need to calculate using the first logic to calculate retention at monthly basis later in code
         */
        date_trunc(month, calendar_date) as calendar_date,
        coalesce(count(distinct iff(is_first_active_month and is_last_active_month, payroll_settings_id, null)), 0)
            as temporary_payroll_settings_monthly
    from int_payroll_settings_activity_daily
    group by 1
),

monthly_deactivated_created_payroll_settings as (
    select
        -- deactivated and created is a cumulative metric so it is possible to do a sum on top of the metric at daily basis
        case
            when date_trunc(month, calendar_date) < date_trunc(month, current_date) then last_day(calendar_date)
            else current_date
        end as calendar_date, -- getting the last day of month or current date to match the other metrics pattern
        sum(new_payroll_settings) as new_payroll_settings_monthly,
        sum(deactivated_payroll_settings) as deactivated_payroll_settings_monthly
    from daily_payroll_setting_aggregation
    group by 1
),

/*
    Retention is calculated by taking the number of IDs that end the period active and that started the same period active.
    The formula to calculate it is: the number of active IDs in the start of the period (last number)
        - the IDs deactivated + the IDs created and deactivated in the same period
 */
daily_retention as (
    select
        calendar_date,
        lag(active_payroll_settings, 1) over (order by calendar_date) as lag_active_payroll_settings,
        round((lag_active_payroll_settings + temporary_payroll_settings - deactivated_payroll_settings) / lag_active_payroll_settings, 4)
            as retention
    from daily_payroll_setting_aggregation
),

monthly_retention_and_temporary as (
    select
        active.calendar_date,
        temp.temporary_payroll_settings_monthly,
        lag(active.active_payroll_settings_monthly, 1) ignore nulls over (order by active.calendar_date) as lag_active_payroll_settings_monthly,
        round(
            (lag_active_payroll_settings_monthly + temp.temporary_payroll_settings_monthly - dc.deactivated_payroll_settings_monthly)
            / lag_active_payroll_settings_monthly, 4
        ) as retention_monthly
    from monthly_active_payroll_settings as active
        inner join monthly_temporary_payroll_settings as temp
            on date_trunc(month, active.calendar_date) = temp.calendar_date
        inner join monthly_deactivated_created_payroll_settings as dc
            on active.calendar_date = dc.calendar_date
),

final as (
    select
        -- IDs
        -- Strings
        -- Numerics
        dm.active_payroll_settings,
        dm.deactivated_payroll_settings,
        dm.new_payroll_settings,
        dm.temporary_payroll_settings,
        dr.retention,
        /*
            Month value will be represented by the last day of month or current_date.
            For other days the value will be 0.
         */
        coalesce(ma.active_payroll_settings_monthly, 0) as active_payroll_settings_monthly,
        coalesce(mdc.new_payroll_settings_monthly, 0) as new_payroll_settings_monthly,
        coalesce(mdc.deactivated_payroll_settings_monthly, 0) as deactivated_payroll_settings_monthly,
        coalesce(mrt.temporary_payroll_settings_monthly, 0) as temporary_payroll_settings_monthly,
        coalesce(mrt.retention_monthly, 0) as retention_monthly,
        -- Booleans
        -- Dates
        dm.calendar_date

    from daily_payroll_setting_aggregation as dm
        left join monthly_active_payroll_settings as ma
            on dm.calendar_date = ma.calendar_date
        left join daily_retention as dr
            on dm.calendar_date = dr.calendar_date
        left join monthly_retention_and_temporary as mrt
            on dm.calendar_date = mrt.calendar_date
        left join monthly_deactivated_created_payroll_settings as mdc
            on dm.calendar_date = mdc.calendar_date
)

select *
from final
