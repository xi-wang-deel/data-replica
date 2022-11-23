{{ config(
    materialized = "table",
    schema = "dbt_emails",
    tags = ["daily", "emails"]
) }}

select
    ev.email_id,
    ev.recipient as email_address,
    cp.subject as email_subject,
    cp.campaign_name,
    cp.type,
    null as email_data,
    min(ev.event_created_at) as email_created_at

from {{ ref('stg_hubspot_email_events') }} ev
left join {{ ref('stg_hubspot_email_campaigns') }} cp
    on cp.campaign_id = ev.email_campaign_id
group by 1,2,3,4,5,6