{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

with chat_load as (
    select
        cast(date_trunc('month', tag.created_date) as date) as month,
        tag.tag,
        tag.team_name,
        tic.custom_root_cause_support,
        count(*) as tag_count,
        sum(count(*)) over(partition by tag.team_name, tic.custom_root_cause_support) as total_tag_count_per_crcs
    from {{ source('zendesk_support', 'ticket') }} as tic
        join {{ ref('zd_tickets_tag') }} as tag
            on tag.ticket_id = tic.id
        join {{ ref('zd_groups') }} as g
            on g.id = tic.group_id
    where
        g.name in ('Support L1', 'Support L2')
    group by 1,2,3,4
),

active_contracts as (
    select
        date_trunc('month', day) as month,
        sum(count_total_contracts_active) as count_total_contracts_active,
        sum(count_eor_contracts_active) as count_eor_contracts_active,
        sum(count_total_contracts_active) - sum(count_eor_contracts_active) as count_contractor_contracts_active
    from {{ ref('client_activity') }}
    where is_month_last_day_or_now = 1
    group by 1
    order by 1 desc
),

active_clients as (
    select
        date_trunc('month',day) as month,
        count(distinct client_id) as count_active_clients
    from {{ ref('client_activity') }}
    where count_total_invoices_paid_at > 0
    group by 1
),

active_contractors as (
    select
        date_trunc('month', day) as month,
        count(distinct contractor_id) as count_active_contractors
    from {{ ref('contractor_activity') }}
    where count_total_invoices_paid_at > 0
    group by 1
)

select
    cl.month,
    cl.tag,
    cl.custom_root_cause_support,
    iff(dense_rank() over(partition by cl.team_name order by cl.total_tag_count_per_crcs desc) <= 10,
        cl.custom_root_cause_support,
        'Other root causes') as custom_root_cause_support_top_10,
    cl.team_name,
    cl.tag_count,
    ac.count_total_contracts_active,
    ac.count_eor_contracts_active,
    ac.count_contractor_contracts_active,
    acl.count_active_clients,
    acn.count_active_contractors
from
     active_contracts ac
     left join chat_load cl
        on cl.month = ac.month
     left join active_clients acl
        on acl.month = ac.month
     left join active_contractors acn
        on acn.month = ac.month
