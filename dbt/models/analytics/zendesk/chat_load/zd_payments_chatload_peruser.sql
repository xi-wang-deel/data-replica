{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

with chat_load as (
    select 
        cast(date_trunc('month', tic.updated_at) as date) as month,
        case 
            when (lower(tic.custom_root_cause_support) like 'integration%'
                or lower(tag.tag) like '%integration%')
                then 'integrations'
            when (lower(tic.custom_root_cause_support) like 'account%' 
                or lower(tag.tag) in ('account_setup', 'account_verification', 'compliance/legal', 'edd_verification',
                    'deel_perks', 'deel_insurance', 'possible_ato', 'delete_account', 'email_change',
                    'login_issues', 'notifications', 'team_settings')) 
                then 'home'
            when (lower(tic.custom_root_cause_support) like 'eor%'
                or lower(tag.tag) like '%eor%')
                then 'eor'
            when (lower(tic.custom_root_cause_support) like 'payment%'
                and (lower(tag.tag) like '%payment%' or lower(tag.tag) like '%withdrawal%'))
                then 'payments'
            when (lower(tic.custom_root_cause_support) like 'contractor%'
                or (lower(tag.tag) like '%contract%'
                    and lower(tag.tag) not like '%account%'
                    and lower(tag.tag) not like '%payment%' and lower(tag.tag) not like '%withdrawal%'))
                then 'contracts' 
            else 'other' 
        end as team_name,
        count(*) as counts
    from 
        {{ ref('stg_zendesk_support_deel__tickets_tag') }} as tag
        left join {{ ref('int_zendesk_support_deel__tickets') }} as tic
            on tag.ticket_id = tic.ticket_id
    where 
        lower(tag.tag) not in ('migrated_from_intercom', 'payments__deel_card__general_information', 'e-mail_documentations_to_eor_accountants_')
        and tic.via_channel = 'api'
    group by 1,2
),

active_clients as (
    select 
        date_trunc('month', day) as month, 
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
)

select 
    clients.month as month,
    clients.counts + contr.counts as active_users,
    c.counts as total_conversations,
    c.counts / (clients.counts + contr.counts)::float as payment_chat_load_per_user
from 
    chat_load c
    join active_clients clients 
        on c.month = clients.month
    join active_contractors contr 
        on c.month = contr.month
where 
    (clients.month >= current_date() - interval '6 month')
    and c.team_name = 'payments'
order by 1
