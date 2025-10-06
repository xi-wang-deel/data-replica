-- int_wiki__page_maintenance_tickets.sql

{{
  config(
    materialized = 'table',
    schema = 'deel_wiki',
    unique_key = 'maintenance_ticket_id',
    tags = ['daily']
  )
}}

with maintenance_tickets as (
    select *
    from {{ ref('stg_deel_wiki__jira_tickets') }}
    where ticket_created_at >= '2024-10-23'  /* first date of the first cycle, previous records were tests made in production */
),

maintenance_cycles as (
    select *
    from {{ ref('stg_deel_wiki__maintenance_cycles') }}
),

maintenance_tickets_status_changes as (
    select *
    from {{ ref('stg_deel_wiki__jira_ticket_status_changes') }}
),

settings as (

    select *
    from {{ ref('stg_deel_wiki__settings') }}
    where settings_key = 'maintenance'
),

pages as (
    select *
    from {{ ref('int_wiki__pages') }}
),

int_jira_issues as (
    select
        issue_key,
        coalesce(customfield_18154_sla_due_date, due_date) as ticket_due_date,
        assignee_name,
        assignee_email,
        status_name as ticket_status

    from {{ ref('int_jira_deel__issues') }}
    where project_key = 'ODF'
),

-- Assign numerical ranks to each status to represent the workflow's progression
maintenance_tickets_status_ranks as (
    select
        'Open' as ticket_status,
        'Open' as adjusted_ticket_status,
        false as was_resolved,
        1 as status_rank
    union all
    select
        'In Progress' as ticket_status,
        'In Progress' as adjusted_ticket_status,
        false as was_resolved,
        2 as status_rank
    union all
    --'Rejected' and 'Closed' tickets are considered as 'Resolved'
    select
        'Rejected' as ticket_status,
        'Resolved' as adjusted_ticket_status,
        true as was_resolved,
        3 as status_rank
    union all
    select
        'Closed' as ticket_status,
        'Resolved' as adjusted_ticket_status,
        true as was_resolved,
        3 as status_rank
    union all
    select
        'Resolved' as ticket_status,
        'Resolved' as adjusted_ticket_status,
        true as was_resolved,
        4 as status_rank
    union all
    select
        'Reopened' as ticket_status,
        'Open' as adjusted_ticket_status,
        false as was_resolved,
        5 as status_rank
),

-- Select and join the status changes with their ranks, calculate the minimum future status rank
valid_status_changes as (
    select
        mtsc.maintenance_ticket_id,
        mtsc.ticket_status,
        mtsr.adjusted_ticket_status,
        mtsc.status_change_created_at,
        mtsr.status_rank,
        min(mtsr.status_rank) over (
            partition by mtsc.maintenance_ticket_id
            order by mtsc.status_change_created_at
            rows between 1 following and unbounded following
        ) as min_future_status_rank
    from maintenance_tickets_status_changes as mtsc
        left join maintenance_tickets_status_ranks as mtsr on mtsc.ticket_status = mtsr.ticket_status

    -- use qualify to filter for valid status changes
    qualify
        min_future_status_rank is null or min_future_status_rank >= mtsr.status_rank
),

tickets_status_changes as (

-- Aggregate valid timestamps for each status
    select
        maintenance_ticket_id,
        min(case when adjusted_ticket_status = 'Open' then status_change_created_at end) as open_at,
        min(case when adjusted_ticket_status = 'In Progress' then status_change_created_at end) as in_progress_at,
        min(case when adjusted_ticket_status = 'Resolved' then status_change_created_at end) as resolved_at
    from valid_status_changes
    group by 1
),

maintenance_tickets_calculations as (
    select
        -- IDs
        mt.maintenance_ticket_id,
        mt.page_id,

        -- Strings
        --assignees on the wiki db are not updated when changed in jira
        iji.assignee_name,
        iji.assignee_email,
        iji.ticket_status,
        mtsr.adjusted_ticket_status,
        mt.jira_issue_key,
        mt.jira_issue_url,

        -- Numerics
        row_number() over (
            partition by mt.page_id order by mt.ticket_created_at desc
        ) as rank_newest,
        row_number() over (
            partition by mt.page_id order by mt.ticket_created_at asc
        ) as rank_oldest,

        -- Booleans
        coalesce(rank_newest = 1, false) as is_latest_maintenance_ticket,
        coalesce(iji.ticket_due_date < current_date() and mtsr.was_resolved = false, false) as is_overdue,
        coalesce(tsc.resolved_at::date > iji.ticket_due_date, false) as was_overdue,
        coalesce(mtsr.was_resolved = false, false) as is_open,
        mtsr.was_resolved,

        -- Dates
        iji.ticket_due_date,
        mt.ticket_created_date,

        -- Timestamps
        mt.ticket_created_at,
        mt.ticket_updated_at,
        tsc.open_at,
        tsc.in_progress_at,
        tsc.resolved_at,

        -- Date Diff Calculations
        datediff('hour', tsc.open_at, tsc.resolved_at) as hours_open_to_resolved_status

    from maintenance_tickets as mt
        left join tickets_status_changes as tsc
            on mt.maintenance_ticket_id = tsc.maintenance_ticket_id
        left join int_jira_issues as iji
            on mt.jira_issue_key = iji.issue_key
        left join maintenance_tickets_status_ranks as mtsr
            on iji.ticket_status = mtsr.ticket_status

),

maintenance_settings as (
    select
        page_rule.value:path::string as root_folder,
        s.settings_value:cycleInterval::int as cycle_interval_months

    from settings as s,
        lateral flatten(input => s.settings_value:pageRules) as page_rule
),

page_root_folder as (
    select
        page_id,
        root_folder,
        page_created_at,
        page_updated_at

    from pages
),

pages_maintenance_cycles_interval as (
    select
        mc.page_id,
        coalesce(nullifzero(mc.cycle_interval_months), ms.cycle_interval_months) as cycle_interval_months,
        prf.page_created_at,
        prf.page_updated_at

    from maintenance_cycles as mc
        left join page_root_folder as prf
            on mc.page_id = prf.page_id
        inner join maintenance_settings as ms
            on prf.root_folder = ms.root_folder
),

maintenance_cycles_calculations as (
    select
        mtc.*,
        pci.cycle_interval_months,
        pci.page_created_at,
        pci.page_updated_at,
        lag(mtc.ticket_created_at::date) over (
            partition by mtc.page_id
            order by mtc.ticket_created_at
        ) as previous_maintenance_cycle_date,
        coalesce(
            lead(mtc.ticket_created_at::date) over (partition by mtc.page_id order by mtc.ticket_created_at),
            dateadd(month, pci.cycle_interval_months, greatest(mtc.ticket_created_at, pci.page_updated_at)::date)
        ) as next_maintenance_cycle_date,
        datediff('day', previous_maintenance_cycle_date, mtc.ticket_created_at::date) as actual_cycle_days,
        datediff('day', current_date(), next_maintenance_cycle_date) as days_until_next_cycle

    from maintenance_tickets_calculations as mtc
        left join pages_maintenance_cycles_interval as pci
            on mtc.page_id = pci.page_id

),

final as (
    select
        -- IDs
        maintenance_ticket_id,
        page_id,

        -- Strings
        assignee_name,
        assignee_email,
        ticket_status,
        adjusted_ticket_status,
        jira_issue_key,
        jira_issue_url,

        -- Numerics
        rank_newest,
        rank_oldest,
        cycle_interval_months,

        -- Booleans
        is_latest_maintenance_ticket,
        is_open,
        is_overdue,
        was_overdue,
        was_resolved,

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
        resolved_at,

        -- Date Diff Calculations
        hours_open_to_resolved_status,
        actual_cycle_days,
        days_until_next_cycle

    from maintenance_cycles_calculations
)

select *
from final
