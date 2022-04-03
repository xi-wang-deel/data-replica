{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "zendesk_support",
    tags = ["zendesk_support"]
) }}

with first_updated_date_per_tag as (
    select
        ticket_id,
        tag,
        min(updated) as first_update_date
    from {{ ref('zd_tickets_tag_history') }}
    where tagged = true
    group by 1,2
)

select
    tag.ticket_id,
    tag.tag,
    case
        -- 1st layer - check custom_root_cause_support field, it has the priority over the tag name
        when lower(tic.custom_root_cause_support) like 'contractor%' then 'Contracts'
        when lower(tic.custom_root_cause_support) like 'eor%' then 'EOR'
        when lower(tic.custom_root_cause_support) like 'integration%' then 'Integrations'
        when lower(tic.custom_root_cause_support) like 'account%'
            or lower(tic.custom_root_cause_support) like 'product_general%' then 'Home'
        when lower(tic.custom_root_cause_support) like 'payment%' then 'Payments'
        when lower(tic.custom_root_cause_support) like 'other%' then 'Other'

        -- 2nd layer - check individual tags
        when lower(tag.tag) like 'contract%' then 'Contracts'
        when lower(tag.tag) like 'eor%' then 'EOR'
        when lower(tag.tag) like 'integration%' then 'Integrations'
        when lower(tag.tag) ilike 'product_general%'
            or lower(tag.tag) in ('account_setup', 'account_verification', 'compliance/legal', 'edd_verification',
                                    'deel_perks', 'deel_insurance', 'possible_ato', 'delete_account', 'email_change',
                                    'login_issues', 'notifications', 'team_settings') then 'Home'
        when lower(tag.tag) like 'payment%'
            or lower(tag.tag) like 'withdrawal%' then 'Payments'
        else 'Other'
    end as team_name,
    fud.first_update_date as created_date
from {{ source('zendesk_support', 'ticket') }} as tic
    join {{ source('zendesk_support', 'ticket_tag') }} as tag
        on tag.ticket_id = tic.id
    join first_updated_date_per_tag fud
        on fud.ticket_id = tic.id
        and fud.tag = tag.tag