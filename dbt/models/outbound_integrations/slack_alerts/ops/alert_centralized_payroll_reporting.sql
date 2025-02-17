-- alert_centralized_payroll_reporting.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts'],
) }}

with submissions as (
    select *
    from {{ ref('slack_deel__centralized_payroll_reporting') }}
),

slack_users as (
    select
        slack_user_id,
        profile_email
    from {{ ref('stg_slack_deel__users') }}
),

countries as (
    select
        country_code,
        ':flag-' || lower(country_code) || ':' as country_flag,
        assigned_regional_leads_list,
        assigned_team_leads_list
    from submissions
    qualify row_number() over (partition by country_code order by submission_id desc) = 1
),

flatten_regional as (
    select
        c.country_code,
        trim(fr.value::string) as assigned_regional_lead
    from countries as c,
        lateral flatten(input => split(c.assigned_regional_leads_list, ',')) as fr
),

flatten_team as (
    select
        c.country_code,
        trim(ft.value::string) as assigned_team_lead
    from countries as c,
        lateral flatten(input => split(c.assigned_team_leads_list, ',')) as ft
),

regional_leads as (
    select distinct
        fr.country_code,
        '<@' || rlsu.slack_user_id || '>' as slack_mention,
        rlsu.profile_email as email
    from flatten_regional as fr
        left join slack_users as rlsu
            on fr.assigned_regional_lead = rlsu.profile_email
),

team_leads as (
    select distinct
        ft.country_code,
        '<@' || tlsu.slack_user_id || '>' as slack_mention,
        tlsu.profile_email as email
    from flatten_team as ft
        left join slack_users as tlsu
            on ft.assigned_team_lead = tlsu.profile_email
),

aggregated_regional as (
    select
        country_code,
        listagg(slack_mention, ', ')
        within group (order by email) as regional_leads_slack_mentions
    from regional_leads
    group by country_code
),

aggregated_team as (
    select
        country_code,
        listagg(slack_mention, ', ')
        within group (order by email) as team_leads_slack_mentions
    from team_leads
    group by country_code
),

aggr_leads_slack_uid as (
    select
        c.country_code,
        c.country_flag,
        coalesce(ar.regional_leads_slack_mentions, '') as regional_leads_slack_mentions,
        coalesce(at.team_leads_slack_mentions, '') as team_leads_slack_mentions
    from countries as c
        left join aggregated_regional as ar
            on c.country_code = ar.country_code
        left join aggregated_team as at
            on c.country_code = at.country_code
),

last_week_submissions as (
    select
        country_code,
        is_reporting_submission_late,
        case
            when total_cases_delta_above_threshold = 0 then ':tada: *100% Club: All KPIs met:*'
            when total_cases_delta_above_threshold = 1 then ':warning: *1 KPI Missed: One KPI fell short:*'
            else '*2+ KPIs Missed: Multiple KPIs missed:* :exclamation:'
        end as kpi_category,
        case
            when total_cases_delta_above_threshold = 0 then 1
            when total_cases_delta_above_threshold = 1 then 2
            else 3
        end as kpi_category_sorting,
        case
            when is_reporting_submission_late then '*Late:* :alarm_clock:'
            else '*On-Time:* :white_check_mark:'
        end as time_reporting_status,
        case
            when is_reporting_submission_late then 1
            else 2
        end as time_reporting_status_sorting
    from submissions
    where submission_week = dateadd(week, -1, date_trunc(week, current_date()))
),

base as (
    select
        a.country_code,
        a.country_flag,
        a.regional_leads_slack_mentions,
        a.team_leads_slack_mentions,
        l.kpi_category,
        l.kpi_category_sorting,
        coalesce(l.time_reporting_status, '*Missing:* :x:') as reporting_status,
        coalesce(l.time_reporting_status_sorting, 3) as reporting_status_sorting
    from aggr_leads_slack_uid as a
        left join last_week_submissions as l
            on a.country_code = l.country_code
),

kpi_lines as (
    select
        kpi_category,
        kpi_category_sorting,
        listagg(
            '  - ' || country_flag || ' ' || regional_leads_slack_mentions || ', ' || team_leads_slack_mentions,
            '\n'
        ) within group (order by country_code) as country_lines
    from base
    group by kpi_category, kpi_category_sorting
),

kpi_text as (
    select
        listagg(
            '- ' || kpi_category || '\n' || country_lines,
            '\n\n'
        ) within group (order by kpi_category_sorting) as kpi_section
    from kpi_lines
),

reporting_lines as (
    select
        reporting_status,
        reporting_status_sorting,
        listagg(
            '  - ' || country_flag || ' ' || regional_leads_slack_mentions || ', ' || team_leads_slack_mentions,
            '\n'
        ) within group (order by country_code) as country_lines
    from base
    group by reporting_status, reporting_status_sorting
),

reporting_text as (
    select
        listagg(
            '- ' || reporting_status || '\n' || country_lines,
            '\n\n'
        ) within group (order by reporting_status_sorting) as reporting_section
    from reporting_lines
)

select
    '*Weekly Payroll KPI Update*' || '\n\n'
    || '*KPI Triggers:*' || '\n'
    || kt.kpi_section || '\n\n'
    || '*Reporting Timeliness:*' || '\n'
    || rt.reporting_section || '\n\n'
    || 'Let''s keep our reporting sharp and on schedule!' as message
from kpi_text as kt
    cross join reporting_text as rt
