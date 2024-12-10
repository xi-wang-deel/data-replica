-- int_marketing_campaigns

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
) }}

with business_units as (
    select * from {{ ref('business_unit_campaign_category_mapping') }}
),

marketing_programs as (
    select
        {{ dbt_utils.generate_surrogate_key(['utm_medium',
                                'utm_source',
                                'is_searchbrand_type',
                                'is_abm_campaign']
                              ) }} as marketing_program_unique_key,
        *
    from {{ ref('marketing_program_mapping') }}
),

manual_inputs as (
    select distinct platform_source
    from {{ ref('stg_paid_platforms__paid_platforms_manual_inputs') }}
),

-- Sendgrid& Hubspot emails for prospects
email_campaigns as (
    select
        utm_source,
        utm_medium,
        campaign_id,
        campaign_name,
        campaign_join_key,
        created_at,
        last_seen_at,
        1 as priority
    from {{ ref('int_email_campaigns') }}
),

paid_platform_campaigns as (
    select
        platform_source,
        platform_medium,
        campaign_id::varchar as campaign_id,
        campaign_name,
        campaign_join_key,
        min(traffic_date) as created_at,
        max(traffic_date) as last_seen_at,
        1 as priority
    from {{ ref('int_paid_platforms') }}
    group by 1, 2, 3, 4, 5, 8
),

braze_email_banner as (
    -- Braze emails for existing customers
    select
        email_sends.campaign_id,
        'email' as utm_medium,
        min(email_sends.send_time) as created_at,
        max(email_sends.send_time) as last_seen_at
    from {{ ref('stg_braze__email_send') }} as email_sends
    group by 1

    union all

    select
        banner_sends.campaign_id,
        'banner' as utm_medium,
        min(banner_sends.send_time) as created_at,
        max(banner_sends.send_time) as last_seen_at
    from {{ ref('stg_braze__contentcard_send') }} as banner_sends
    group by 1
),

braze_campaigns as (
    select
        'braze' as utm_source,
        beb.utm_medium,
        beb.campaign_id,
        cn.campaign_name,
        beb.campaign_id as campaign_join_key,
        beb.created_at,
        beb.last_seen_at,
        1 as priority
    from braze_email_banner as beb
        left join
            {{ ref('stg_braze__campaign_names') }} as cn
            on
                beb.campaign_id = cn.campaign_id
),

utm_campaigns as (
    select
        utm_source,
        utm_medium,
        campaign_id,
        campaign_name,
        campaign_join_key,
        created_at,
        last_seen_at,
        2 as priority
    from {{ ref('int_utm_campaigns') }}
),

unioned as (
    select * from email_campaigns
    union all
    select * from paid_platform_campaigns
    union all
    select * from utm_campaigns
    union all
    select * from braze_campaigns
),

google_campaigns_fixed as (
    -- Due to our campaign name generator naming, YT campaigns come through as YT on Attribution but Google on Platform,
    -- We override the platform value upstream, so have to set it back to the original value here for the qualify to
    -- work
    select
        *,
        iff(utm_source = 'youtube', 'google', utm_source) as corrected_utm_source,
        iff(utm_medium in ('paid-video', 'display'), 'paid-search', utm_medium) as corrected_utm_medium
    from unioned
),

deduped as (
    select *
    from google_campaigns_fixed
    /* Deduplicate campaigns by ranking records.
       Prioritize platform data over SF campaign data in paid_platform_campaigns, as SF often lacks a Campaign ID.
    */
    qualify row_number() over (
        partition by corrected_utm_source, corrected_utm_medium, lower(campaign_join_key)
        order by priority asc, last_seen_at desc, campaign_id asc
    ) = 1
),

with_extracted_fields as (
    select
        utm_source,
        utm_medium,
        try_to_numeric(campaign_id) as campaign_id,
        campaign_name,
        campaign_join_key,
        created_at,
        last_seen_at,
        split_part(campaign_name, '_', 1) as geo_info,
        split_part(campaign_name, '_', 2) as campaign_group,
        split_part(campaign_name, '_', 3) as campaign_type,
        split_part(campaign_name, '_', 4) as vendor,
        split_part(campaign_name, '_', 5) as ad_type,
        split_part(campaign_name, '_', 6) as campaign_details,
        split_part(campaign_name, '_', 7) as campaign_category,
        split_part(campaign_name, '_', 8) as company_size
    from deduped
),

with_campaign_params as (
    select
        *,
        split_part(geo_info, '-', 1) as region,
        split_part(geo_info, '-', 2) as tier,
        split_part(geo_info, '-', 3) as country_code,
        split_part(campaign_details, '-', 1) as audience,
        split_part(campaign_details, '-', 2) as targeting,
        split_part(campaign_details, '-', 3) as other_details,
        case
            when region in ('nam', 'latam') then 'AMS'
            when region = 'africa' then 'EMEA'
            when region in ('emea', 'ams', 'apac', 'brazil') then upper(region)
            else 'no_region_attributed'
        end as deel_region,
        case
            when company_size like '%smb%' then 'SMB'
            when company_size like '%ent%' then 'ENT'
            when company_size like '%mm%' then 'MM'
            else 'no_segment_attributed'
        end as segment,
        coalesce(campaign_type ilike '%searchbrand%', false) as is_searchbrand_type,
        coalesce(campaign_name ilike '%abm%', false) as is_abm_campaign,
        case
            when lower(campaign_group) = 'aware' then 'awareness'
            when lower(campaign_group) in ('consider', 'engage', 'community', 'event', 'decision') then 'consideration'
            when lower(campaign_group) = 'acq' then 'conversion'
            when lower(campaign_group) in ('cycle', 'operat') then 'lifecycle'
        end as funnel_stage,
        {{ dbt_utils.generate_surrogate_key(['utm_medium',
                                'utm_source',
                                'is_searchbrand_type',
                                'is_abm_campaign']
                              ) }} as marketing_program_unique_key
    from with_extracted_fields

),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['wcp.utm_source',
                                'wcp.utm_medium',
                                'wcp.campaign_join_key']
                              ) }} as unique_key,
        wcp.*,
        coalesce(bu.business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(bu.primary_product_code, 'no_primary_product_attributed') as primary_product_code,
        coalesce(mp.marketing_program, 'no_marketing_program_attributed') as marketing_program,
        coalesce(mp.marketing_team, 'no_marketing_team_attributed') as marketing_team,
        iff(
            mp.has_utm_content = true
            or mi.platform_source is not null, 1, 0
        ) as has_utm_content
    from with_campaign_params as wcp
        left join business_units as bu
            on wcp.campaign_category = bu.domain_product_name
        left join marketing_programs as mp
            on wcp.marketing_program_unique_key = mp.marketing_program_unique_key
        left join manual_inputs as mi
            on wcp.utm_source = mi.platform_source
)

select * from final
