-- int_marketing_emails

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
) }}

with prospect_email_events as (
    select * from {{ ref('int_email_events') }}
),

marketing_campaigns as (
    select * from {{ ref('int_tmp_marketing_campaigns') }}
),

prospect_email_stats as (
    select
        created_at::date as traffic_date,
        coalesce(lower(email_campaign_id::varchar),'no_campaign_attributed') as campaign_join_key,
        source as traffic_source,
        'prospect_email' as marketing_program,
        'lifecycle' as marketing_team,
        count(case when email_event = 'Sent' then email_event_id end) as emails_sent,
        count(case when email_event = 'Opened' then email_event_id end) as emails_opened,
        count(case when email_event = 'Clicked' then email_event_id end) as emails_clicked,
        count(case when email_event = 'Delivered' then email_event_id end) as emails_delivered,
        count(case when email_event = 'Opted Out' then email_event_id end) as emails_unsubscribed,
    from prospect_email_events
    group by all
),

enriched as (
    select
        pes.*,
        coalesce(mc.funnel_stage, 'no_funnel_stage_attributed') as funnel_stage,
        coalesce(mc.business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(mc.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        coalesce(mc.company_size, 'no_segment_attributed') as segment,
        coalesce(mc.deel_region, 'no_region_attributed') as region,
        coalesce(upper(mc.country_code), 'no_country_attributed') as country_code
    from prospect_email_stats as pes
        left join marketing_campaigns as mc
            on pes.marketing_program = mc.marketing_program
            and pes.traffic_source = mc.utm_source
            and pes.campaign_join_key = mc.campaign_join_key
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['traffic_date', 'traffic_source', 'campaign_join_key']) }} as unique_key,
        *
    from enriched
)

select * from final
