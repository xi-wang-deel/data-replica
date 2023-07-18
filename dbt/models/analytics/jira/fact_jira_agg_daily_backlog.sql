-- fact_jira_agg_daily_backlog.sql

{{ config(
    materialized = 'incremental',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'jira',
    tags = ['daily'],
    on_schema_change='sync_all_columns'
) }}

with dates as (
    select
        d.date as d_date,
        d.day as d_day_number

    from
         {{ ref('dim_date') }} as d
    where d.date between '2023-06-14' and dateadd(day, -1, current_date())
),

jira_changelogs as (
    select
        t.issue_id,
        t.created_at,
        t.field_name,
        t.field_updated_at,
        t.status_update,
        t.field_misc_name,
        iff(t.field_name = 'Assignee', t.field_value_updated, null) as assignee_id,
        iff(t.field_name = 'Assignee', t.field_misc_name, null) as assignee,
        iff(t.field_name = 'Team owning the request', t.field_option_name, null) as team_assigned,
        iff(t.field_name = 'Issue Type', t.field_misc_name, null) as issue_type,
        last_value(assignee_id ignore nulls) over (partition by t.issue_id order by t.field_updated_at, assignee_id rows between unbounded preceding and current row) as last_assignee_id,
        last_value(assignee ignore nulls) over (partition by t.issue_id order by t.field_updated_at, assignee rows between unbounded preceding and current row) as last_assignee,
        last_value(team_assigned ignore nulls) over (partition by t.issue_id order by t.field_updated_at, team_assigned rows between unbounded preceding and current row) as last_team_assigned,
        last_value(issue_type ignore nulls) over (partition by t.issue_id order by t.field_updated_at, issue_type rows between unbounded preceding and current row) as last_issue_type

    from
        {{ ref('int_jira_changelogs') }} as t
),

issues_sla_metrics as (
    select
        js.issue_id,
        js.sla_name,
        case
            when js.sla_name = 'Total Processing Time' then ji.tpt_breached_at::timestamp
            when js.sla_name = 'Pending Requestor SLA' then ji.pending_requestor_breached_at::timestamp
            when js.sla_name = 'L3 Processing Time' then ji.l3_breached_at::timestamp
        end as sla_breached_at

    from
        {{ ref('jira_slas') }} as js
    left join {{ ref('int_jira_issues') }} as ji
        on js.issue_id = ji.issue_id
    where js.sla_name in ('Total Processing Time', 'Pending Requestor SLA', 'L3 Processing Time')
    and js.is_sla_breached = true
    and sla_breached_at is not null
),

last_daily_status as (
    select
        t.issue_id,
        t.created_at,
        t.field_updated_at as date_status,
        t.status_update as last_daily_status,
        t.field_misc_name as last_status_category,
        t.last_assignee_id,
        t.last_assignee,
        t.last_team_assigned,
        t.last_issue_type,
        case
            when t.last_issue_type ilike '%TechOps%' and t.last_issue_type not in ('TechOps - Deposit Refunds')
                then 'TechOps - Product Bug Reporting & Technical Operations Request'
            when t.last_issue_type like any('%EX%', '%HRX%')
                then 'Employee Experience Service Desk'
            when t.last_issue_type ilike '%Fintech%' and t.last_issue_type not ilike ('%FinTech - FinCrime%')
                then 'Fintech Service Desk'
            when t.last_issue_type ilike '%FinTech - FinCrime%'
                then 'FinCrime Service Desk'
            when t.last_issue_type ilike '%Core Operations%' or t.last_issue_type in ('TechOps - Deposit Refunds')
                then 'Core Operations Service Desk'
            when t.last_issue_type ilike '%Expansion Operations%'
                then 'Expansion Operations Service Desk'
            when t.last_issue_type ilike '%Legal%' and t.last_issue_type != 'Legal - GDPR, Privacy and Compliance'
                then 'Legal Service Desk'
            when t.last_issue_type = 'Legal - GDPR, Privacy and Compliance'
                then 'Data Privacy Service Desk'
            when t.last_issue_type ilike '%Immigration and Mobility%'
                then 'Immigration and Mobility Service Desk'
            when t.last_issue_type ilike '%Customer Success %'
                then 'Customer Success Service Desk'
        end as ops_sd_subcategory

    from
        jira_changelogs as t
    where t.field_name = 'Status'
    qualify row_number() over(partition by t.issue_id, date_trunc('day', t.field_updated_at) order by t.field_updated_at desc) = 1
),

status_valid_snapshot as (
    select
        issue_id,
        created_at,
        last_assignee_id,
        last_assignee,
        last_team_assigned,
        last_issue_type,
        ops_sd_subcategory,
        date_trunc('day', date_status) as valid_from,
        last_daily_status as status,
        last_status_category as status_category,
        lead(date_trunc('day', date_status)) over (partition by issue_id order by date_status asc) as valid_to

    from
        last_daily_status
),

jira_issues as (
    select
        dates.d_date,
        dates.d_day_number,
        sv.issue_id,
        sv.status,
        sv.status_category,
        sv.last_assignee_id as assignee_id,
        sv.last_assignee as assignee,
        sv.last_team_assigned as team_assigned,
        sv.ops_sd_subcategory,
        datediff('days', sv.created_at, dates.d_date) as days_since_created,
        iff(ts.sla_breached_at is not null and ts.sla_name = 'Total Processing Time', 1, 0) as is_tpt_sla_breached

    from
        dates
        left join status_valid_snapshot as sv
            on sv.valid_from < dateadd(day, 1, dates.d_date) and (sv.valid_to > dates.d_date or sv.valid_to is null)
        left join issues_sla_metrics as ts
            on ts.issue_id = sv.issue_id
        and date_trunc('day', ts.sla_breached_at) < dateadd(day, 1, dates.d_date)
        qualify
            sv.valid_from = max(sv.valid_from) over (partition by sv.issue_id, dates.d_date)
),

final as (
    select

        -- Primary key
        {{ dbt_utils.surrogate_key(['d_date', 'issue_id']) }} as key,

        -- IDs
        issue_id,
        assignee_id,

        -- Strings
        status,
        status_category,
        team_assigned,
        ops_sd_subcategory,
        assignee,

        -- Numerics
        d_day_number,
        days_since_created,


        -- Booleans
        is_tpt_sla_breached,


        -- Dates
        d_date


        -- Timestamps


        -- Semi-structured data


    from
        jira_issues
    where status_category not in ('Done')
    order by d_date asc, issue_id asc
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
    where d_date > (select max(d_date) from {{ this }})
    {% endif -%}
