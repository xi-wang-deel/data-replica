-- int_jira_deel__daily_activity

{{ config(
    materialized = 'incremental',
    transient = false,
    schema = 'ops',
    unique_key = 'key',
    tags = ['daily'],
    on_schema_change='sync_all_columns'
) }}

with issue_field_history as ( -- noqa: PRS
    select *
    from {{ ref('base_jira_deel__field_history') }} -- noqa: PRS
    where field_id in ('status', 'assignee', 'customfield_10416', 'issuetype')
    qualify
        row_number() over (
            partition by
                issue_id, field_name,
                date_trunc('day', field_updated_at)
            order by field_updated_at desc
        ) = 1
),

issues as (
    select
        issue_id,
        created_at::date as created_at,
        resolved_at::date as resolved_at
    from
        {{ ref('int_jira_deel__issues') }}
),

status_category as (
    select
        st.id as status_id,
        stc.name as status_category_name
    from {{ ref('stg_jira_deel__status') }} as st
        left join {{ ref('stg_jira_deel__status_category') }} as stc
            on st.status_category_id = stc.id
),

issues_sla_metrics as (
    select
        slas_.issue_id,
        slas_.sla_name,
        slas_.sla_breached_at

    from
        {{ ref('base_jira_deel__slas') }} as slas_
    where
        slas_.sla_name in ('Total Processing Time', 'Pending Requestor SLA', 'L3 Processing Time')
        and slas_.is_sla_breached = true
        and slas_.sla_breached_at is not null
),

dates as (
    select
        dates.date as d_date,
        dates.day as d_day_number

    from
        {{ ref('dim_date') }} as dates
    where dates.date between '2023-06-14' and dateadd(day, -1, current_date())
),

daily_valid_snapshot as (
    select
        changelogs.issue_id,
        changelogs.field_name,
        issues.created_at,
        issues.resolved_at,
        changelogs.field_updated_at,
        changelogs.field_value_raw,
        changelogs.field_value_name,
        status_category.status_category_name,
        date_trunc('day', changelogs.field_updated_at) as valid_from,
        coalesce(
            lead(date_trunc('day', changelogs.field_updated_at))
                over (partition by changelogs.issue_id, changelogs.field_name order by changelogs.field_updated_at asc),
            dateadd(day, 1, issues.resolved_at),
            dateadd(day, 1, current_date)
        ) as valid_to

    from
        issue_field_history as changelogs
        left join issues as issues
            on changelogs.issue_id = issues.issue_id
        left join status_category as status_category
            on
                changelogs.field_value_raw::string = status_category.status_id::string
                and changelogs.field_name = 'Status'
),

daily_aggregation as (
    select
        dates.d_date,
        dates.d_day_number,
        valid_s.issue_id,
        max(valid_s.created_at) as created_at,
        max(valid_s.resolved_at) as resolved_at,
        max(iff(valid_s.field_name = 'Status', valid_s.field_value_name, null)) as last_daily_status,
        max(iff(valid_s.field_name = 'Status', valid_s.status_category_name, null)) as last_daily_status_category,
        max(iff(valid_s.field_name = 'Assignee', valid_s.field_value_raw, null)) as last_daily_assignee_id,
        max(iff(valid_s.field_name = 'Reporter', valid_s.field_value_name, null)) as last_daily_reporter_id,
        max(iff(valid_s.field_name = 'Assignee', valid_s.field_value_name, null)) as last_daily_assignee,
        max(iff(valid_s.field_name = 'Reporter', valid_s.field_value_name, null)) as last_daily_reporter,
        max(iff(valid_s.field_name = 'Team owning the request', valid_s.field_value_name, null)) as last_daily_team_assigned,
        max(iff(valid_s.field_name = 'Issue Type', valid_s.field_value_name, null)) as last_daily_issue_type

    from
        dates
        left join daily_valid_snapshot as valid_s
            on
                valid_s.valid_from < dateadd(day, 1, dates.d_date)
                and (dates.d_date < valid_s.valid_to)
                and (dates.d_date < coalesce(dateadd(day, 1, resolved_at), dateadd(day, 1, current_date)))
    group by 1, 2, 3
),

jira_issues as (
    select
        daily_a.d_date,
        daily_a.d_day_number,
        daily_a.issue_id,
        daily_a.resolved_at,
        daily_a.last_daily_status as status,
        daily_a.last_daily_status_category as status_category,
        lag(daily_a.last_daily_status_category)
            over (partition by daily_a.issue_id order by daily_a.d_date asc) as previous_status_category,
        daily_a.last_daily_assignee_id as assignee_id,
        daily_a.last_daily_assignee as assignee,
        daily_a.last_daily_team_assigned as team_assigned,
        case
            when daily_a.last_daily_issue_type ilike '%TechOps%' and daily_a.last_daily_issue_type not in ('TechOps - Deposit Refunds')
                then 'TechOps - Product Bug Reporting & Technical Operations Request'
            when daily_a.last_daily_issue_type like any ('%EX%', '%HRX%')
                then 'Employee Experience Service Desk'
            when daily_a.last_daily_issue_type ilike '%Fintech%' and daily_a.last_daily_issue_type not ilike ('%FinTech - FinCrime%')
                then 'Fintech Service Desk'
            when daily_a.last_daily_issue_type ilike '%FinTech - FinCrime%'
                then 'FinCrime Service Desk'
            when daily_a.last_daily_issue_type ilike '%Core Operations%' or daily_a.last_daily_issue_type in ('TechOps - Deposit Refunds')
                then 'Core Operations Service Desk'
            when daily_a.last_daily_issue_type ilike '%Expansion Operations%'
                then 'Expansion Operations Service Desk'
            when daily_a.last_daily_issue_type ilike '%Legal - %' and daily_a.last_daily_issue_type != 'Legal - GDPR, Privacy and Compliance'
                then 'Legal Service Desk'
            when daily_a.last_daily_issue_type = 'Legal - GDPR, Privacy and Compliance'
                then 'Data Privacy Service Desk'
            when daily_a.last_daily_issue_type ilike '%Immigration and Mobility%'
                then 'Immigration and Mobility Service Desk'
            when daily_a.last_daily_issue_type = 'Mobility Sales'
                then 'Mobility Sales Service Desk'
            when daily_a.last_daily_issue_type ilike '%Customer Success %'
                then 'Customer Success Service Desk'
            when daily_a.last_daily_issue_type ilike '%Finance %'
                then 'Finance Service Desk'
            when daily_a.last_daily_issue_type ilike '%RevOps - %'
                then 'RevOps Service Desk'
            when daily_a.last_daily_issue_type ilike '%Legal Corp - %'
                then 'Legal Corp Service Desk'
            when daily_a.last_daily_issue_type = 'Credit Control - Credit Control'
                then 'Credit Control Service Desk'
        end as ops_sd_subcategory,
        datediff('days', daily_a.created_at, daily_a.d_date) as days_since_created,
        iff(sla_m.sla_name = 'Total Processing Time' and sla_m.sla_breached_at is not null, true, false) as is_tpt_sla_breached

    from daily_aggregation as daily_a
        left join issues_sla_metrics as sla_m
            on
                daily_a.issue_id = sla_m.issue_id
                and sla_m.sla_name = 'Total Processing Time'
                and date_trunc('day', sla_m.sla_breached_at) < dateadd(day, 1, daily_a.d_date)
),

final as (
    select

        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['issues.d_date', 'issues.issue_id']) }} as key,

        -- IDs
        issues.issue_id,
        issues.assignee_id,

        -- Strings
        issues.status,
        issues.status_category,
        issues.team_assigned,
        issues.ops_sd_subcategory,
        issues.assignee,
        user1.email as assignee_email,

        -- Numerics
        issues.d_day_number,
        issues.days_since_created,
        iff(issues.resolved_at = issues.d_date, true, false) as resolved_on_this_date,


        -- Booleans
        issues.is_tpt_sla_breached,
        iff(issues.previous_status_category is null and issues.days_since_created = 0, true, null) as is_created,
        iff(issues.status_category != 'Done' and issues.previous_status_category = 'Done', true, null) as is_reopened,
        iff(issues.status_category != 'Done' and resolved_on_this_date = false, true, null) as is_backlog,
        iff(issues.status_category = 'Done' or resolved_on_this_date = true, true, null) as is_solved,


        -- Dates
        issues.d_date


        -- Timestamps


        -- Semi-structured data


    from
        jira_issues as issues
        left join {{ ref('stg_jira_deel__user') }} as user1
            on issues.assignee_id = user1.id
    where
        issues.previous_status_category is null
        or (issues.status_category = 'Done' and issues.previous_status_category != 'Done')
        or issues.status_category != 'Done'
)

select
    final.*,
    -- Identify incremental records
    {% if is_incremental() -%} --noqa: disable=PRS
        'incremental'::text
    {%- else -%}
        'full'::text
    {%- endif %} as build_source
from final
-- Filtering rows on an incremental run
{% if is_incremental() -%}
    where final.d_date > (select max(d_date) from {{ this }})
{% endif -%}--noqa: LT12
