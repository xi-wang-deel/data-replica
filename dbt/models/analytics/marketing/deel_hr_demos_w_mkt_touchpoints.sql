{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["hourly", "marketing"]
) }}

with hubspot_email_events as (
    select
        lastest_hubspot_id,
        min(event_created_at) as hubspot_email_click_time
    from --transformation.dbt_emails.stg_hubspot_email_events
        {{ ref('stg_hubspot_email_events') }}
    where email_campaign_id = 242871997
        and event_type = 'CLICK'
    group by 1
)

select
    case when c.contact_id is not null then 'Contact'
         when l.lead_id is not null then 'Lead'
         else 'Account'
    end as type,
    e.event_id,
    e.who_id,
    e.what_id,
    e.account_id,
    e.owner_id,
    e.subject,
    e.created_date,
    e.activity_date_time,
    e.start_date_time,
    e.end_date_time,
    e.inbound_product_interest,
    e.meeting_type_cp,
    e.response_status_cp,
    coalesce(c.hubspot_id, l.hubspot_id) as hubspot_id,
    he.hubspot_email_click_time,
    iff(attr.id is not null, true, false) as is_attributed,
    attr.created_date as attributed_date,
    attr.channel_group_first_touch,
    attr.channel_group_last_touch,
    attr.channel_first_touch,
    attr.channel_last_touch,
    attr.campaign_first_touch,
    attr.campaign_last_touch
from --transformation.dbt_salesforce.stg_salesforce_events e
    {{ ref('stg_salesforce_events') }} e
left join ---transformation.dbt_salesforce.active_salesforce_contacts c
    {{ ref('active_salesforce_contacts') }} c
    on e.who_id = c.contact_id
left join --transformation.dbt_salesforce.active_salesforce_leads l
    {{ ref('active_salesforce_leads') }} l
    on e.who_id = l.lead_id
left join --analytics.dbt_marketing.fact_inbound_leads attr
    {{ ref('fact_inbound_leads') }} attr
    on e.who_id = attr.id
left join hubspot_email_events he
    on he.lastest_hubspot_id = coalesce(c.hubspot_id, l.hubspot_id)
where e.inbound_product_interest = 'HRIS'
    and e.activity_date_time::date >= '2023-01-22'
    and e.is_deleted = false