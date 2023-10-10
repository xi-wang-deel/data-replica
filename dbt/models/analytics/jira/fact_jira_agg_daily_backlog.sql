-- fact_jira_agg_daily_backlog.sql

{{ config(
    materialized = 'incremental',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'jira',
    tags = ['daily'],
    on_schema_change='sync_all_columns',
    persist_docs={"relation": true, "columns": true}
) }}

with dates as (
    select
        d.date as d_date,
        d.day as d_day_number

    from
         {{ ref('dim_date') }} as d
    where d.date between '2023-06-14' and dateadd(day, -1, current_date())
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
        {{ ref('int_jira_deel__slas') }} as js
    left join {{ ref('int_jira_deel__issues') }} as ji
        on js.issue_id = ji.issue_id
    where js.sla_name in ('Total Processing Time', 'Pending Requestor SLA', 'L3 Processing Time')
    and js.is_sla_breached = true
    and sla_breached_at is not null
),

daily_valid_snapshot as (
    select
        t.issue_id,
        t.field_name,
        t.created_at,
        t.field_updated_at,
        t.status_update,
        t.field_value_updated,
        t.field_option_name,
        t.field_misc_name,
        date_trunc('day', field_updated_at) as valid_from,
        lead(date_trunc('day', field_updated_at)) over (partition by issue_id, t.field_name order by field_updated_at asc) as valid_to

    from
        {{ ref('int_jira_deel__changelogs') }} as t
    where t.field_name in ('Status', 'Assignee', 'Team owning the request', 'Issue Type')
    qualify row_number() over(partition by t.issue_id, t.field_name, date_trunc('day', t.field_updated_at) order by t.field_updated_at desc) = 1
    order by 1, 2, 3
),

daily_aggregation as (
    select
        dates.d_date,
        dates.d_day_number,
        sv.issue_id,
        max(sv.created_at) as created_at,
        max(iff(sv.field_name = 'Status', sv.status_update, null)) as last_daily_status,
        max(iff(sv.field_name = 'Status', sv.field_misc_name, null)) as last_daily_status_category,
        max(iff(sv.field_name = 'Assignee', sv.field_value_updated, null)) as last_daily_assignee_id,
        max(iff(sv.field_name = 'Reporter', sv.field_value_updated, null)) as last_daily_reporter_id,
        max(iff(sv.field_name = 'Assignee', sv.field_misc_name, null)) as last_daily_assignee,
        max(iff(sv.field_name = 'Reporter', sv.field_misc_name, null)) as last_daily_reporter,
        max(iff(sv.field_name = 'Team owning the request', sv.field_option_name, null)) as last_daily_team_assigned,
        max(iff(sv.field_name = 'Issue Type', sv.field_misc_name, null)) as last_daily_issue_type

    from
        dates
        left join daily_valid_snapshot as sv
            on sv.valid_from < dateadd(day, 1, dates.d_date) and (sv.valid_to > dates.d_date or sv.valid_to is null)
        group by 1, 2, 3
        having last_daily_status_category != 'Done'
        order by 1 asc, 3 desc
),

jira_issues as (
    select
        p.d_date,
        p.d_day_number,
        p.issue_id,
        p.last_daily_status as status,
        p.last_daily_status_category as status_category,
        p.last_daily_assignee_id as assignee_id,
        p.last_daily_assignee as assignee,
        p.last_daily_team_assigned as team_assigned,
        case
            when p.last_daily_issue_type ilike '%TechOps%' and p.last_daily_issue_type not in ('TechOps - Deposit Refunds')
                then 'TechOps - Product Bug Reporting & Technical Operations Request'
            when p.last_daily_issue_type like any('%EX%', '%HRX%')
                then 'Employee Experience Service Desk'
            when p.last_daily_issue_type ilike '%Fintech%' and p.last_daily_issue_type not ilike ('%FinTech - FinCrime%')
                then 'Fintech Service Desk'
            when p.last_daily_issue_type ilike '%FinTech - FinCrime%'
                then 'FinCrime Service Desk'
            when p.last_daily_issue_type ilike '%Core Operations%' or p.last_daily_issue_type in ('TechOps - Deposit Refunds')
                then 'Core Operations Service Desk'
            when p.last_daily_issue_type ilike '%Expansion Operations%'
                then 'Expansion Operations Service Desk'
            when p.last_daily_issue_type ilike '%Legal - %' and p.last_daily_issue_type != 'Legal - GDPR, Privacy and Compliance'
                then 'Legal Service Desk'
            when p.last_daily_issue_type = 'Legal - GDPR, Privacy and Compliance'
                then 'Data Privacy Service Desk'
            when p.last_daily_issue_type ilike '%Immigration and Mobility%'
                then 'Immigration and Mobility Service Desk'
            when p.last_daily_issue_type ilike '%Customer Success %'
                then 'Customer Success Service Desk'
            when p.last_daily_issue_type ilike '%Finance %'
                then 'Finance Service Desk'
            when p.last_daily_issue_type ilike '%RevOps - %'
                then 'RevOps Service Desk'
            when p.last_daily_issue_type ilike '%Legal Corp - %'
                then 'Legal Corp Service Desk'
        end as ops_sd_subcategory,
        datediff('days', p.created_at, p.d_date) as days_since_created,
        iff(ts.sla_name = 'Total Processing Time' and ts.sla_breached_at is not null, 1, 0) as is_tpt_sla_breached

    from daily_aggregation as p
    left join issues_sla_metrics as ts
        on ts.issue_id = p.issue_id
        and ts.sla_name = 'Total Processing Time'
        and date_trunc('day', ts.sla_breached_at) < dateadd(day, 1, p.d_date)
    order by 1 asc, 3 desc
),

final as (
    select

        -- Primary key
        {{ dbt_utils.surrogate_key(['j.d_date', 'j.issue_id']) }} as key,

        -- IDs
        j.issue_id,
        j.assignee_id,

        -- Strings
        j.status,
        j.status_category,
        j.team_assigned,
        j.ops_sd_subcategory,
        j.assignee,
        u.email as assignee_email,

        -- Numerics
        j.d_day_number,
        j.days_since_created,


        -- Booleans
        j.is_tpt_sla_breached,


        -- Dates
        j.d_date


        -- Timestamps


        -- Semi-structured data


    from
        jira_issues as j
    left join {{ ref('stg_jira_deel__user') }} as u
        on j.assignee_id = u.id
    where j.status_category not in ('Done')
    order by j.d_date asc, j.issue_id asc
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
