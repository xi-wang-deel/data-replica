{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

select
    sf_email,
    sf_name,
    sf_country,
    sf_no_of_contractors,
    sf_staus,
    sf_unqualified_reson,
    sf_lead_source,
    sf_partner_ref_code,
    sf_lead_created_date,
    sf_first_demo_date,
    sf_no_show_date,
    sf_is_converted,
    sf_converted_date,
    sf_opp_stage_name,
    opportunity_id,
    is_heap_joined,
    channel_first_touch                         as channel,
    campaign_first_touch                        as campaign,
    ad_first_touch                              as ad,
    demo_form_submitted * 0.5                   as demo_form_submitted,
    demo_booked * 0.5                           as demo_booked,
    demo_completed * 0.5                        as demo_completed,
    demo_converted * 0.5                        as demo_converted,
    demo_closed * 0.5                           as demo_closed
--from dev_analytics.dbt_marketing.fact_inbound_leads
from {{ref('fact_inbound_leads')}}
union all
select
    sf_email,
    sf_name,
    sf_country,
    sf_no_of_contractors,
    sf_staus,
    sf_unqualified_reson,
    sf_lead_source,
    sf_partner_ref_code,
    sf_lead_created_date,
    sf_first_demo_date,
    sf_no_show_date,
    sf_is_converted,
    sf_converted_date,
    sf_opp_stage_name,
    opportunity_id,
    is_heap_joined,
    channel_last_touch,
    campaign_last_touch,
    ad_last_touch,
    demo_form_submitted * 0.5 as demo_form_submitted,
    demo_booked * 0.5 as demo_booked,
    demo_completed * 0.5 as demo_completed,
    demo_converted * 0.5 as demo_converted,
    demo_closed * 0.5 as demo_closed
--from dev_analytics.dbt_marketing.fact_inbound_leads
from {{ref('fact_inbound_leads')}}