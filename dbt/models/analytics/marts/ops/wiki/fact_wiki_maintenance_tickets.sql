-- fact_wiki_maintenance_tickets.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_wiki',
    unique_key = 'maintenance_ticket_id',
    tags = ['daily']
  )
}}
with final as (
    select
        -- IDs
        maintenance_ticket_id,
        page_id,

        -- Strings
        assignee_email,
        ticket_status,
        jira_issue_key,
        jira_issue_url,

        -- Numerics
        rank_newest,
        rank_oldest,
        cycle_interval_months,

        -- Booleans
        is_latest_maintenance_ticket,
        is_overdue,
        was_overdue,
        is_open,
        was_resolved,
        was_rejected,
        was_closed,

        -- Dates
        ticket_created_date,
        ticket_due_date,
        previous_maintenance_cycle_date,
        next_maintenance_cycle_date,

        -- Timestamps
        ticket_created_at,
        ticket_updated_at,
        page_created_at,
        page_updated_at,
        open_at,
        in_progress_at,
        reopened_at,
        resolved_at,
        rejected_at,
        closed_at,

        -- Date Diff Calculations
        hours_open_to_resolved_status,
        actual_cycle_days,
        days_until_next_cycle

    from {{ ref('int_wiki__page_maintenance_tickets') }}
)

select *
from final
