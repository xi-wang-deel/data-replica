{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

with chat_loads as (
    select
        tic.id as ticket_id,
        cast(date_trunc('month', tic.last_root_cause_date) as date) as month,
        tic.last_chat_load_root_cause,
        tic.root_cause_team as team_name,
        zd_groups.name as group_name,
        1 as ticket_counts
    from {{ ref('zd_tickets') }} as tic
    left join {{ ref('zd_groups') }} as zd_groups on tic.group_id = zd_groups.id
    where tic.last_chat_load_root_cause not in ('other__internal_email', 'other__duplicate_conversation__duplicate_conversation',
    'other__random/spam__random/spam')
),

oshd_tickets as (
    select
        cast(date_trunc('month', oshd.created_at) as date) as month,
        sum(case when (oshd.team_handling = 'Payments Team' or oshd.oshd_team_handling = 'Payments Engineering Team') then 1 else 0 end) as payments_oshd_tickets,
        sum(case when (oshd.team_handling = 'EOR Team' or oshd.oshd_team_handling = 'EOR Engineering Team') then 1 else 0 end) as eor_oshd_tickets,
        sum(case when (oshd.team_handling = 'Contract Team' or oshd.oshd_team_handling = 'Contracts Engineering Team') then 1 else 0 end) as contracts_oshd_tickets
    from {{ ref('fact_jira_issues') }} oshd
    where oshd.project_key = 'OSHD'
    group by 1
),

active_contracts as (
    select
        date_trunc('month', day) as month,
        sum(count_total_contracts_active) as count_total_contracts_active,
        sum(count_eor_contracts_active) as count_eor_contracts_active
    from {{ ref('fact_client_activity') }}
    where is_month_last_day_or_now = 1
    group by 1
    order by 1 desc
),

active_clients as (
    select
        date_trunc('month',day) as month,
        count(distinct client_id) as total_active_clients
    from {{ ref('fact_client_activity') }}
    where count_total_invoices_paid_at > 0
    group by 1
),

active_contractors as (
    select
        date_trunc('month', day) as month,
        count(distinct contractor_id) as total_active_contractors
    from {{ ref('fact_contractor_activity') }}
    where count_total_invoices_paid_at > 0
    group by 1
)

select
    b.month,
    b.ticket_id,
    b.team_name,
    b.group_name,
    b.last_chat_load_root_cause,
    b.ticket_counts,
    a.count_total_contracts_active,
    a.count_eor_contracts_active,
    a.count_total_contracts_active - a.count_eor_contracts_active as count_contractor_contracts_active,
    c.total_active_clients,
    d.total_active_contractors,
    e.payments_oshd_tickets,
    e.eor_oshd_tickets,
    e.contracts_oshd_tickets
from
     active_contracts a
     left join chat_loads b
        on a.month = b.month
     left join active_clients c
        on a.month = c.month
     left join active_contractors d
        on a.month = d.month
     left join oshd_tickets e
        on a.month = e.month
