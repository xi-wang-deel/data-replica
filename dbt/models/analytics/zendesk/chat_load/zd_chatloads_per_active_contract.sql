{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

with chat_load as (

select CAST(date_trunc('month', tic.updated_at) AS DATE) as month,
       CASE WHEN (lower(tic.custom_root_cause_support) LIKE 'integration%' OR lower(tag.tag) LIKE '%integration%') THEN 'Integrations'
            WHEN (lower(tic.custom_root_cause_support) LIKE 'account%' OR lower(tag.tag) in ('account_setup', 'account_verification',  'compliance/legal', 'edd_verification',
                                    'deel_perks', 'deel_insurance', 'possible_ato', 'delete_account', 'email_change',
                                    'login_issues', 'notifications', 'team_settings')) THEN 'Home'
            WHEN (lower(tic.custom_root_cause_support) LIKE 'eor%' OR lower(tag.tag) LIKE '%eor%') THEN 'EOR'
            WHEN (lower(tic.custom_root_cause_support) LIKE 'payment%' AND (lower(tag.tag) LIKE '%payment%' OR lower(tag.tag) LIKE '%withdrawal%')) THEN 'Payments'
            WHEN (lower(tic.custom_root_cause_support) LIKE 'contractor%' OR (lower(tag.tag) LIKE '%contract%' AND lower(tag.tag) NOT LIKE '%account%'
                                 AND lower(tag.tag) NOT LIKE '%payment%' AND lower(tag.tag) NOT LIKE '%withdrawal%'))
                                 THEN 'Contracts' ELSE 'Other' END AS team_name,
       count(*) as counts
from {{ref('zd_tickets_tag')}} as tag
left join {{ref('zd_tickets')}} as tic ON tag.ticket_id = tic.id
where lower(tag.tag) NOT IN ('migrated_from_intercom','payments__deel_card__general_information','e-mail_documentations_to_eor_accountants_')
and tic.via_channel = 'api'
group by 1,2
),

date_base as (
    -- select generate_series('2020-01-01', current_date() - interval '1 day', '1 day'::interval) as day
      select
      dateadd(
        day,
        '-' || row_number() over (order by null),
        dateadd(day, '+1', current_date())
      ) as day
    from table (generator(rowcount => 640))
),

active_contracts as (
    select
    t.day,
    count(*) as total
    from date_base t
    left join {{ active_snapshot('contract_snapshot') }} c on c.created_at <= t.day
        and (c.completed_at >= t.day or c.completed_at is null)
        and c.contract_id > 0
        and c.status in ('in_progress', 'completed', 'processing_payment', 'waiting_for_client_payment')
    left join {{ active_snapshot('profile_snapshot') }} p on c.client_profile_id = p.profile_id
    where c.contract_id > 0
    group by 1
),

active_contracts_month as (
    select
    DATE_TRUNC('month', day)::DATE AS MONTH,
    total
    from active_contracts
    where (day in ('2020-06-30', '2020-07-31', '2020-08-31', '2020-09-30', '2020-10-31', '2020-11-30', '2020-12-31', '2021-01-31', '2021-02-28', '2021-03-31', '2021-04-30', '2021-05-31', '2021-06-30', '2021-07-31', '2021-08-31', '2021-09-30', '2021-10-31', '2021-11-30', '2021-12-31') or day=CAST((current_date() - 1) as date))
)

select
a.month,a.team_name, a.counts::float / b.total as chat_load_over_active_contracts
from chat_load a
left join active_contracts_month b on a.month = b.month

