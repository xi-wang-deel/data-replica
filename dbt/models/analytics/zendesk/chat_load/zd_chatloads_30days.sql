{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
)}}

with chatload_30days as (

    select tag.tag as tag_name,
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
where tic.created_at  >= current_date() - interval'1 month'
AND lower(tag.tag) NOT IN ('migrated_from_intercom','payments__deel_card__general_information','e-mail_documentations_to_eor_accountants_')
and tic.via_channel = 'api'
group by 1,2
)

select * from chatload_30days