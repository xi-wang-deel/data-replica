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
        listagg(slack_mention, ', ') within group (order by email) as regional_leads_slack_mentions
    from regional_leads
    group by country_code
),

aggregated_team as (
    select
        country_code,
        listagg(slack_mention, ', ') within group (order by email) as team_leads_slack_mentions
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
        end as reporting_status,
        case
            when is_reporting_submission_late then 1
            else 2
        end as reporting_status_sorting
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
        coalesce(l.reporting_status, '*Missing:* :x:') as reporting_status,
        coalesce(l.reporting_status_sorting, 3) as reporting_status_sorting
    from aggr_leads_slack_uid as a
        left join last_week_submissions as l
            on a.country_code = l.country_code
),

-- Aggregations for Celebrations
celebration_kpi as (
    select
        listagg('  - ' || country_flag || ' ' || regional_leads_slack_mentions || ', ' || team_leads_slack_mentions, '\n')
        within group (order by country_code) as list_items
    from base
    where kpi_category_sorting = 1
),

celebration_reporting as (
    select
        listagg('  - ' || country_flag || ' ' || regional_leads_slack_mentions || ', ' || team_leads_slack_mentions, '\n')
        within group (order by country_code) as list_items
    from base
    where reporting_status_sorting = 2
),

-- Aggregations for Warnings
warning_kpi_1 as (
    select
        listagg('  - ' || country_flag || ' ' || regional_leads_slack_mentions || ', ' || team_leads_slack_mentions, '\n')
        within group (order by country_code) as list_items
    from base
    where kpi_category_sorting = 2
),

warning_kpi as (
    select
        listagg('  - ' || country_flag || ' ' || regional_leads_slack_mentions || ', ' || team_leads_slack_mentions, '\n')
        within group (order by country_code) as list_items
    from base
    where kpi_category_sorting = 3
),

warning_late as (
    select
        listagg('  - ' || country_flag || ' ' || regional_leads_slack_mentions || ', ' || team_leads_slack_mentions, '\n')
        within group (order by country_code) as list_items
    from base
    where reporting_status_sorting = 1
),

warning_missing as (
    select
        listagg('  - ' || country_flag || ' ' || regional_leads_slack_mentions || ', ' || team_leads_slack_mentions, '\n')
        within group (order by country_code) as list_items
    from base
    where reporting_status_sorting = 3
)

select
    ':bar_chart: *Weekly Payroll KPI Update* :bar_chart:' || '\n\n'
    || '• Submission Week: ' || to_char(date_trunc('week', current_date()), 'MM/DD/YYYY') || '\n'
    || '• Analyzed Week: ' || to_char(date_trunc('week', dateadd(week, -1, current_date())), 'MM/DD/YYYY') || '\n'
    || '• Check the <https://deel.cloud.looker.com/dashboards/5645|:looker: Slack Centralized Payroll Reporting Controls> Dash for more details.'
    || '\n\n'
    || '• *Missed KPIs:* A difference higher than 3% to the Looker SOT at the moment the alert was triggered is considered a missed KPI.'
    || '\n'
    || ' - For Ops tools KPIs, the SOT is the <https://deel.cloud.looker.com/dashboards/4153|Country Payroll Performance - One Pager> dash.' || '\n'
    || ' - For Capacity Management, the SOT is the <https://deel.cloud.looker.com/dashboards/4639|PRM Coverage Dashboard> dash.' || '\n\n'
    || '• *Late submissions:* Any submission after Wednesday 8am UTC is considered Late.' || '\n\n'
    || '- **Celebrations:**' || '\n'
    || '   - :tada: *100% Club: All KPIs met:*' || '\n'
    || coalesce(ck.list_items, 'None') || '\n'
    || '   -  *On-Time:* :white_check_mark: ' || '\n'
    || coalesce(cr.list_items, 'None') || '\n\n'
    || '- *Warning for further improvement:*' || '\n'
    || '   - :warning: *1 KPI Missed: One KPI fell short:* ' || '\n'
    || coalesce(wk1.list_items, 'None') || '\n'
    || '   -  *2+ KPIs Missed: Multiple KPIs missed:* :exclamation:' || '\n'
    || coalesce(wk.list_items, 'None') || '\n'
    || '   - *Late:* :alarm_clock: ' || '\n'
    || coalesce(wl.list_items, 'None') || '\n'
    || '   -  *Missing:* :x: ' || '\n'
    || coalesce(wm.list_items, 'None') || '\n\n'
    || 'Let''s keep our reporting sharp and on schedule!' as message
from celebration_kpi as ck
    cross join celebration_reporting as cr
    cross join warning_kpi_1 as wk1
    cross join warning_kpi as wk
    cross join warning_late as wl
    cross join warning_missing as wm
