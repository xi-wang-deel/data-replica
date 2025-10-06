{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["hourly", "marketing"]
) }}

select
    c.name as campaign_name,
    c.id as campaign_id,
    iff(((c.name ilike '%paid%' and not c.name ilike '%book a demo%') or c.name ilike '%linkedin ad%'), true, false) as is_paid_campaign,
    c.created_date as campaign_created_date,
    cm.id as campaign_member_id,
    cm.lead_id,
    cm.contact_id,
    cm.name,
    cm.title,
    cm.country,
    cm.city,
    cm.email,
    cm.phone,
    cm.mobile_phone,
    cm.do_not_call,
    cm.lead_source,
    cm.company_or_account,
    cm.type as recipient_type,
    c.type as campaign_type,
    coalesce(li.hubspot_id, lo.hubspot_id) as hubspot_id,
    coalesce(li.created_date, lo.created_date) as object_created_date,
    coalesce(li.first_demo_date, lo.first_demo_date) as first_demo_date,
    1 as sent,
    iff(li.id is not null or lo.id is not null, 1, 0) as object_created,
    iff(li.demo_booked = 1 or lo.demo_booked = 1, 1, 0) as demo_booked,
    iff(li.demo_completed = 1 or lo.demo_completed = 1, 1, 0) as demo_completed,
    iff(li.converted_to_opp = 1 or lo.converted_to_opp = 1, 1, 0) as converted_to_opp,
    iff(li.opp_closed_won = 1 or lo.opp_closed_won = 1, 1, 0) as opp_closed_won
from --raw.salesforce.campaign_member cm
    {{ source('salesforce', 'campaign_member') }} as cm
    left join --raw.salesforce.campaign c
        {{ source('salesforce', 'campaign') }} as c
        on cm.campaign_id = c.id
    left join --analytics.dbt_marketing.fact_inbound_leads li
        {{ ref('fact_inbound_leads') }} as li
        on li.id = coalesce(cm.lead_id, cm.contact_id)
    left join --analytics.dbt_marketing.fact_outbound_leads lo
        {{ ref('fact_outbound_leads') }} as lo
        on lo.id = coalesce(cm.lead_id, cm.contact_id)
