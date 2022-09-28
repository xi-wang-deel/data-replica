{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["hourly", "marketing"]
) }}

select
    c.name as campaign_name,
    c.id as campaign_id,
    iff(c.name ilike '%paid%', 1, 0) as is_paid_campaign,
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
    cm.type,
    l.created_date as lead_created_date,
    l.first_demo_date_c as first_demo_booked_date,
    1 as sent,
    iff(cm.lead_id is not null, 1, 0) as form_submitted,
    iff(l.is_converted = true or l.first_demo_date_c is not null, 1, 0) as demo_booked,
    iff(l.is_converted = true or (l.first_demo_date_c is not null
            and l.no_show_date_c is null
            and l.first_demo_date_c::timestamp <= current_timestamp), 1, 0) as demo_completed,
    iff(l.is_converted = true, 1, 0) as demo_converted,
    iff(o.stage_name = 'Closed Won', 1, 0) as demo_closed
from --raw.salesforce.campaign_member cm
    {{ source('salesforce', 'campaign_member') }} cm
left join --raw.salesforce.campaign c
        {{ source('salesforce', 'campaign') }} c
    on c.id = cm.campaign_id
left join --raw.salesforce.lead l
        {{ source('salesforce', 'lead') }} l
    on l.id = cm.lead_id
left join --raw.salesforce.opportunity o
        {{ source('salesforce', 'opportunity') }} o
    on o.id = l.converted_opportunity_id