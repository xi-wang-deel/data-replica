{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

with chat_load as (
    select
        cast(date_trunc('month', tic.updated_at) as date) as month,
        tag.tag as tag_name,
        his.value as custom_root_cause_support,
        tag.team_name as team_name,
        count(*) as counts
    from 
        {{ ref('zd_tickets') }} as tic
        left join {{ ref('zd_tickets_field_history') }} as his
        on tic.id = his.ticket_id and his.field_name in ('360026775198')
        left join {{ ref('zd_tickets_tag') }} as tag
        on tic.id = tag.ticket_id
    where
        lower(tag.tag) not in ('migrated_from_intercom', 'payments__deel_card__general_information', 'e-mail_documentations_to_eor_accountants_')
    group by 1,2,3,4
),

active_contracts as (
    select
        date_trunc('month', day) as month,
        sum(count_total_contracts_active) as total,
        sum(count_eor_contracts_active) as total_eor
    from {{ ref('client_activity') }}
    where is_month_last_day_or_now = 1
    group by 1
    order by 1 desc
),

active_clients as (
    select
        date_trunc('month',day) as month,
        count(distinct client_id) as counts
    from {{ ref('client_activity') }}
    where count_total_invoices_paid_at > 0
    group by 1
),

active_contractors as (
    select
        date_trunc('month', day) as month,
        count(distinct contractor_id) as counts
    from {{ ref('contractor_activity') }}
    where count_total_invoices_paid_at > 0
    group by 1
)

select
    b.month,
    b.team_name,
    b.tag_name,
    b.custom_root_cause_support,
    b.counts,
    a.total as total_contracts,
    a.total - a.total_eor as total_contractor_contracts,
    a.total_eor as total_eor_contracts,
    c.counts as clients,
    d.counts as contractors
from
     active_contracts a
     left join chat_load b
        on a.month = b.month
     left join active_clients c
        on a.month = c.month
     left join active_contractors d
        on a.month = d.month
