{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

with chatload_30days as (
    select
           tag.tag as tag_name,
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
where tic.created_at >= current_date() - interval '1 month'
and lower(tag.tag) not in ('migrated_from_intercom', 'payments__deel_card__general_information', 'e-mail_documentations_to_eor_accountants_')
and tic.via_channel = 'api'
group by 1,2
)

select * from chatload_30days