{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

select
    tag.tag,
    tag.ticket_id,
    -- check if we use that?
       case
        when
            lower(tic.custom_root_cause_support) like 'integration%'
            or lower(tag.tag) like '%integration%'
            then 'Integrations'
        when
            lower(tic.custom_root_cause_support) like 'account%'
            or lower(tag.tag) in ('account_setup', 'account_verification', 'compliance/legal', 'edd_verification',
                                    'deel_perks', 'deel_insurance', 'possible_ato', 'delete_account', 'email_change',
                                    'login_issues', 'notifications', 'team_settings')
            then 'Home'
        when
            lower(tic.custom_root_cause_support) like 'eor%'
            or lower(tag.tag) like '%eor%'
            then 'EOR'
        when
            lower(tic.custom_root_cause_support) like 'payment%'
            and (lower(tag.tag) like '%payment%'
                or lower(tag.tag) like '%withdrawal%')
            then 'Payments'
        when
            lower(tic.custom_root_cause_support) like 'contractor%'
            or (lower(tag.tag) like '%contract%'
                and lower(tag.tag) not like '%account%'
                and lower(tag.tag) not like '%payment%'
                and lower(tag.tag) not like '%withdrawal%')
            then 'Contracts'
        else 'Other'
    end as team_name
from {{ source('zendesk_support', 'ticket_tag') }} as tag
    left join {{ source('zendesk_support', 'ticket') }} as tic
            on tic.id = tag.ticket_id
