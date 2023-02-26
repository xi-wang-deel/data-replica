{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

with chat_load as (
select
       cast(date_trunc('month', tic.updated_at) as date) as month,
       case when (lower(tic.custom_root_cause_support) like 'integration%' or lower(tag.tag) like '%integration%') then 'Integrations'
            when (lower(tic.custom_root_cause_support) like 'account%' or lower(tag.tag) in ('account_setup', 'account_verification', 'compliance/legal', 'edd_verification',
                                    'deel_perks', 'deel_insurance', 'possible_ato', 'delete_account', 'email_change',
                                    'login_issues', 'notifications', 'team_settings')) then 'Home'
            when (lower(tic.custom_root_cause_support) like 'eor%' or lower(tag.tag) like '%eor%') then 'EOR'
            when (lower(tic.custom_root_cause_support) like 'payment%' and (lower(tag.tag) like '%payment%' or lower(tag.tag) like '%withdrawal%')) then 'Payments'
            when (lower(tic.custom_root_cause_support) like 'contractor%' or (lower(tag.tag) like '%contract%' and lower(tag.tag) not like '%account%'
                                 and lower(tag.tag) not like '%payment%' and lower(tag.tag) not like '%withdrawal%'))
                                 then 'Contracts' else 'Other' end as team_name,
       count(*) as counts
from {{ ref('stg_zendesk_support_deel__tickets_tag') }} as tag
left join {{ ref('int_zendesk_support_deel__tickets') }} as tic on tag.ticket_id = tic.ticket_id
where lower(tag.tag) not in ('migrated_from_intercom', 'payments__deel_card__general_information', 'e-mail_documentations_to_eor_accountants_')
and tic.via_channel = 'api'
group by 1,2
),

date_base as (
    select dateadd(day, '-' || row_number() over (order by null), dateadd(day, '+1', current_date())) as day
    from table(generator(rowcount => 640))
),

active_contracts as (
    select
        t.day as day,
        count(*) as total
    from date_base t
    left join {{ active_snapshot('contract_snapshot') }} as c on c.created_at <= t.day
        and (c.completed_at >= t.day or c.completed_at is null)
        and c.contract_id > 0
        and c.status in ('in_progress', 'completed', 'processing_payment', 'waiting_for_client_payment')
    left join {{ active_snapshot('profile_snapshot') }} as p on c.client_profile_id = p.profile_id
    where c.contract_id > 0
    group by 1
),

active_contracts_month as (
    select
        date_trunc('month', day)::date as month,
        total
    from active_contracts
    where (day in ('2020-06-30', '2020-07-31', '2020-08-31', '2020-09-30', '2020-10-31', '2020-11-30', '2020-12-31', '2021-01-31', '2021-02-28', '2021-03-31', '2021-04-30', '2021-05-31', '2021-06-30', '2021-07-31', '2021-08-31', '2021-09-30', '2021-10-31', '2021-11-30', '2021-12-31')
        or day = cast((current_date() - 1) as date))
)

select
    a.month,
    a.team_name,
    (a.counts::float / b.total) as chat_load_over_active_contracts
from chat_load as a
left join active_contracts_month as b on a.month = b.month

