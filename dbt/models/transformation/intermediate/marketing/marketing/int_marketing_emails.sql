-- int_marketing_emails

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
) }}

with prospect_email_events as (
    select *,
        coalesce(lower(email_campaign_id::varchar), 'no_campaign_attributed') as campaign_join_key,
        {{ dbt_utils.generate_surrogate_key(['campaign_join_key', 'source']) }} as marketing_campaign_unique_key,
        'prospect_email' as marketing_program,
        'lifecycle' as marketing_team
    from {{ ref('int_email_events') }}
),

marketing_campaigns as (
    select * from {{ ref('int_tmp_marketing_campaigns') }}
),

enriched as (
    select
        pes.*,
        'no_subregion_attributed' as sub_region,
        coalesce(mc.funnel_stage, 'no_funnel_stage_attributed') as funnel_stage,
        coalesce(mc.business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(mc.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        coalesce(mc.segment, 'no_segment_attributed') as segment,
        coalesce(mc.deel_region, 'no_region_attributed') as region
    from prospect_email_events as pes
        left join marketing_campaigns as mc
            on pes.marketing_campaign_unique_key = mc.unique_key
),

prospect_email_stats as (
    select
        created_at::date as traffic_date,
        source as traffic_source,
        region,
        sub_region,
        funnel_stage,
        segment,
        marketing_program,
        marketing_team,
        business_unit,
        primary_product_code,
        count(case when email_event = 'Sent' then email_event_id end) as emails_sent,
        count(case when email_event = 'Opened' then email_event_id end) as emails_opened,
        count(case when email_event = 'Clicked' then email_event_id end) as emails_clicked,
        count(case when email_event = 'Delivered' then email_event_id end) as emails_delivered,
        count(case when email_event = 'Opted Out' then email_event_id end) as emails_unsubscribed
    from enriched
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(
            ['traffic_date', 'funnel_stage', 'marketing_program', 'marketing_team', 'traffic_source',
            'business_unit', 'primary_product_code', 'segment', 'region', 'sub_region']
        ) }} as unique_key,
        *
    from prospect_email_stats
)

select * from final
