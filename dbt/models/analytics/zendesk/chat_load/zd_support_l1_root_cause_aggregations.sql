{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

with clean_list as (
    select
           tic.ticket_id,
           tic.custom_root_cause_support,
           tic.group_id,
           tic.created_at,
           sum(case when ta.tag ilike ('%spam%') then 1 else 0 end) as is_spam,
           sum(case when ta.tag ilike ('%duplicate%') then 1 else 0 end) as is_dup
    from {{ ref('int_zendesk_support_deel__tickets') }} as tic
        left join {{ ref('stg_zendesk_support_deel__tickets_tag') }} as ta
            on tic.ticket_id = ta.ticket_id
    group by 1,2,3,4
    having is_spam < 1
        and is_dup < 1
),

l1_root_causes_load as (
    select
        cast(date_trunc('month', tic.created_at) as date) as month,
        --tic.custom_root_cause_support,
        case
            when (lower(tic.custom_root_cause_support) ilike 'integration%') then 'Integrations'
            when (lower(tic.custom_root_cause_support) ilike 'account%') then 'Home'
            when (lower(tic.custom_root_cause_support) ilike 'eor%') then 'EOR'
            when (lower(tic.custom_root_cause_support) ilike 'payment%') then 'Payments'
            when (lower(tic.custom_root_cause_support) ilike 'contractor%') then 'Contracts'
            else 'Other'
        end as root_cause_team,
        count(*) as counts
    from 
        clean_list as tic
    where group_id in ('360007931978', '360007960678') --filter CX l1 and L2 -- filtering out dups & spam tickets
    group by 1,2
),

active_contracts as (
    select
        date_trunc('month', day) as month,
        sum(count_total_contracts_active) as total,
        sum(count_eor_contracts_active) as total_eor
    from {{ ref('fact_client_activity') }}
    where is_month_last_day_or_now = 1
    group by 1
    order by 1 desc
),

active_clients as (
    select
        date_trunc('month',day) as month,
        count(distinct client_id) as counts
    from {{ ref('fact_client_activity') }}
    where count_total_invoices_paid_at > 0
    group by 1
),

active_contractors as (
    select
        date_trunc('month', day) as month,
        count(distinct contractor_id) as counts
    from {{ ref('fact_contractor_activity') }}
    where count_total_invoices_paid_at > 0
    group by 1
),

withdrawals as (
    select
        cast(date_trunc('month', created_at) as date) as month,
        count(withdrawal_id) as counts
    from {{ ref('fact_withdrawals') }}
    where status = 'paid'
    group by 1
),

invoices as (
    select
        cast(date_trunc('month', created_at) as date) as month,
        count(invoice_id) as counts
    from {{ ref('fact_invoices') }}
    where contract_id > 0
        and is_paid = true
    group by 1
)

select
    b.month,
    b.root_cause_team,
    b.counts as root_cause_count,
    a.total as total_contracts,
    a.total - a.total_eor as total_contractor_contracts,
    a.total_eor as total_eor_contracts,
    c.counts as total_clients,
    d.counts as total_contractors,
    e.counts as total_withdrawals,
    f.counts as total_invoices
from
    l1_root_causes_load as b
    left join active_contracts as a
        on a.month = b.month
    left join active_clients as c
        on a.month = c.month
    left join active_contractors as d
        on a.month = d.month
    left join withdrawals as e
        on a.month = e.month
    left join invoices as f
        on a.month = f.month

