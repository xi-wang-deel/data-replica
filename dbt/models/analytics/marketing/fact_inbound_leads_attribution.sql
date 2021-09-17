{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

with fact_inbound_leads as(
    select
        fil.sf_email,
        fil.sf_name,
        fil.sf_country,
        fil.sf_no_of_contractors,
        fil.sf_staus,
        fil.sf_unqualified_reson,
        fil.sf_lead_source,
        fil.sf_partner_ref_code,
        fil.sf_lead_created_date,
        fil.sf_first_demo_date,
        fil.sf_no_show_date,
        fil.sf_is_converted,
        fil.sf_converted_date,
        fil.sf_opp_stage_name,
        fil.opportunity_id,
        fil.is_heap_joined,
        fil.country_first_touch,
        fil.country_last_touch,
        fil.channel_first_touch,
        fil.channel_last_touch,
        fil.campaign_first_touch,
        fil.campaign_last_touch,
        fil.ad_first_touch,
        fil.ad_last_touch,
        case when
                coalesce(fil.country_first_touch,'empty') = coalesce(fil.country_last_touch,'empty')
                and coalesce(fil.channel_first_touch,'empty') = coalesce(fil.channel_last_touch,'empty')
                and coalesce(fil.campaign_first_touch,'empty') = coalesce(fil.campaign_last_touch,'empty')
                and coalesce(fil.ad_first_touch,'empty') = coalesce(fil.ad_last_touch,'empty')
            then 0
            else 1
        end as to_split,
        fil.demo_form_submitted,
        fil.demo_booked,
        fil.demo_completed,
        fil.demo_converted,
        fil.demo_closed
    --from DEV_ANALYTICS.DBT_MARKETING.FACT_INBOUND_LEADS fil
    from {{ref('fact_inbound_leads')}} as fil
)
--select to_split, count(*),round(count(*) * 100.0 / sum(count(*)) over(),2) || '%' as pct from fact_inbound_leads group by 1;

select
    fact_inbound_leads.sf_email,
    fact_inbound_leads.sf_name,
    fact_inbound_leads.sf_country,
    fact_inbound_leads.sf_no_of_contractors,
    fact_inbound_leads.sf_staus,
    fact_inbound_leads.sf_unqualified_reson,
    fact_inbound_leads.sf_lead_source,
    fact_inbound_leads.sf_partner_ref_code,
    fact_inbound_leads.sf_lead_created_date,
    fact_inbound_leads.sf_first_demo_date,
    fact_inbound_leads.sf_no_show_date,
    fact_inbound_leads.sf_is_converted,
    fact_inbound_leads.sf_converted_date,
    fact_inbound_leads.sf_opp_stage_name,
    fact_inbound_leads.opportunity_id,
    fact_inbound_leads.is_heap_joined,
    fact_inbound_leads.channel_first_touch                  as channel,
    fact_inbound_leads.campaign_first_touch                 as campaign,
    fact_inbound_leads.ad_first_touch                       as ad,
    fact_inbound_leads.demo_form_submitted                  as demo_form_submitted,
    fact_inbound_leads.demo_booked                          as demo_booked,
    fact_inbound_leads.demo_completed                       as demo_completed,
    fact_inbound_leads.demo_converted                       as demo_converted,
    fact_inbound_leads.demo_closed                          as demo_closed
from fact_inbound_leads
where fact_inbound_leads.to_split = 0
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
    channel_first_touch                         as channel,
    campaign_first_touch                        as campaign,
    ad_first_touch                              as ad,
    demo_form_submitted * 0.5                   as demo_form_submitted,
    demo_booked * 0.5                           as demo_booked,
    demo_completed * 0.5                        as demo_completed,
    demo_converted * 0.5                        as demo_converted,
    demo_closed * 0.5                           as demo_closed
from fact_inbound_leads
where fact_inbound_leads.to_split = 1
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
from fact_inbound_leads
where fact_inbound_leads.to_split = 1