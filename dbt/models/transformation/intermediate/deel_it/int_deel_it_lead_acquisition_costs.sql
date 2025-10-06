-- int_deel_it_lead_acquisition_costs

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

-- Google Ads cost data not available in Snowflake migration
with utm_leads as (

    select
        id as lead_id,
        -- Some leads are created BEFORE the UTM date which is clearly false
        least(
            date_trunc('month', cast(utm_attribution_date as date)),
            date_trunc('month', to_date(created_at, 'YYYY-MM-DD HH24:MI:SS UTC'))
        ) as attribution_date,
        utm_source,
        utm_medium,
        utm_campaign,
        utm_content,
        utm_term
    from {{ ref('stg_hofy_s3__salesforce_leads') }}
    where
        not is_deleted
        and lead_source_category = 'Inbound'
        and lead_source = 'Website'
        and utm_source is not null

),

utm_campaign_counts as (

    select
        attribution_date,
        utm_campaign,
        count(*) as utm_campaign_count
    from utm_leads
    where
        utm_term is null
        and utm_content is null
        and utm_campaign is not null
    group by all

),

utm_content_counts as (

    select
        attribution_date,
        utm_content,
        count(*) as utm_content_count
    from utm_leads
    where
        utm_term is null
        and utm_content is not null
    group by all

),

utm_term_counts as (

    select
        attribution_date,
        utm_term,
        count(*) as utm_term_count
    from utm_leads
    where utm_term is not null
    group by all

),

lead_costs as (

    select
        utm_leads.lead_id,
        utm_leads.attribution_date,
        -- Without Google Ads, we cannot provide cost data
        null as lead_cost_amount,
        null as lead_cost_currency,
        -- UTM attribution data for analysis
        utm_leads.utm_source,
        utm_leads.utm_medium,
        utm_leads.utm_campaign,
        utm_leads.utm_content,
        utm_leads.utm_term,
        -- Attribution counts for analysis
        utm_campaign_counts.utm_campaign_count,
        utm_content_counts.utm_content_count,
        utm_term_counts.utm_term_count
    from utm_leads
        left join utm_campaign_counts
            on
                utm_leads.attribution_date = utm_campaign_counts.attribution_date
                and utm_leads.utm_campaign = utm_campaign_counts.utm_campaign
        left join utm_content_counts
            on
                utm_leads.attribution_date = utm_content_counts.attribution_date
                and utm_leads.utm_content = utm_content_counts.utm_content
        left join utm_term_counts
            on
                utm_leads.attribution_date = utm_term_counts.attribution_date
                and utm_leads.utm_term = utm_term_counts.utm_term

),

final as (

    select
        lead_id,
        attribution_date,
        lead_cost_amount,
        lead_cost_currency,
        utm_source,
        utm_medium,
        utm_campaign,
        utm_content,
        utm_term,
        utm_campaign_count,
        utm_content_count,
        utm_term_count
    from lead_costs

)

select *
from final
