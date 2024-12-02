-- int_tmp_marketing_campaigns

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
) }}

{% set campaign_name_structure = {
    1: 'geo_info',
    2: 'campaign_group',
    3: 'campaign_type',
    4: 'vendor',
    5: 'ad_type',
    6: 'campaign_details',
    7: 'campaign_category',
    8: 'company_size'
    }
%}

with business_units as (
    select * from {{ ref('business_unit_campaign_category_mapping') }}
),

manual_inputs as (
    select distinct platform_source
    from {{ ref('stg_paid_platforms__paid_platforms_manual_inputs') }}
),

-- Sendgrid& Hubspot emails for prospects
email_campaigns as (
    select
        utm_source,
        marketing_program,
        marketing_team,
        campaign_id,
        campaign_name,
        campaign_join_key,
        min(created_at) as created_at,
        max(last_seen_at) as last_seen_at,
        1 as priority
    from {{ ref('int_email_campaigns') }}
    group by all -- to dedup because of utm_medium -- TODO: remove once old models and utm_medium deprecated
),

paid_platform_campaigns as (
    select
        lower(platform_source) as utm_source,
        marketing_program,
        marketing_team,
        campaign_id::varchar as campaign_id,
        campaign_name,
        campaign_join_key,
        min(traffic_date) as created_at,
        max(traffic_date) as last_seen_at,
        1 as priority
    from {{ ref('int_paid_platforms') }}
    group by all
),

braze_email_banner as (
    -- Braze emails for existing customers
    select
        email_sends.campaign_id,
        min(email_sends.send_time) as created_at,
        max(email_sends.send_time) as last_seen_at
    from {{ ref('stg_braze__email_send') }} as email_sends
    group by 1

    union all

    select
        banner_sends.campaign_id,
        min(banner_sends.send_time) as created_at,
        max(banner_sends.send_time) as last_seen_at
    from {{ ref('stg_braze__contentcard_send') }} as banner_sends
    group by 1
),

braze_campaigns as (
    select
        'braze' as utm_source,
        'customer_braze_communications' as marketing_program,
        'lifecycle' as marketing_team,
        beb.campaign_id,
        lower(cn.campaign_name) as campaign_name,
        lower(beb.campaign_id) as campaign_join_key,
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
        marketing_program,
        marketing_team,
        campaign_id,
        campaign_name,
        campaign_join_key,
        min(created_at) as created_at,
        max(last_seen_at) as last_seen_at,
        2 as priority
    from {{ ref('int_utm_campaigns') }}
    group by all -- to dedup because of utm_medium -- TODO: remove once old models and utm_medium deprecated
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

campaigns_adjusted as (
    select
        *,
        -- Due to our campaign name generator naming, YouTube campaigns are labeled inconsistently: as YT in Attribution but as Google in Platform.
        -- The platform value is overridden in upstream for consistency, but here it is reverted to its original value to ensure proper cleaning with qualify.
        iff(utm_source = 'youtube', 'google', utm_source) as adjusted_utm_source,
        -- Priority 2 campaigns in 'utm_campaigns' are not categorized as 'paid_brand_search' but under 'paid_search'. Adjusted to ensure proper cleaning with qualify.
        iff(marketing_program = 'paid_brand_search', 'paid_search', marketing_program) as adjusted_marketing_program
    from unioned
),

deduped as (
    select *
    from campaigns_adjusted
    qualify row_number() over (
        partition by adjusted_utm_source, adjusted_marketing_program, lower(campaign_join_key)
        order by priority asc, last_seen_at desc
    ) = 1
),

with_extracted_fields as (
    select
        utm_source,
        marketing_program,
        marketing_team,
        campaign_id,
        campaign_name,
        campaign_join_key,
        created_at,
        last_seen_at,
        {% for key, value in campaign_name_structure.items() %}
            iff(contains(campaign_name, '_'), split_part(campaign_name, '_', {{ key }}), null) as {{ value }}
            {% if not loop.last %}
                ,
            {% endif %}
        {% endfor %}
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
        coalesce(campaign_type = 'searchbrand', false) as is_searchbrand_type,
        coalesce(targeting = 'abm', false) as is_abm_campaign,
        case
            when campaign_group = 'aware' then 'awareness'
            when campaign_group in ('consider', 'engage', 'community', 'event', 'decision') then 'consideration'
            when campaign_group = 'acq' then 'conversion'
            when campaign_group in ('cycle', 'operat') then 'lifecycle'
            else 'no_funnel_stage_attributed'
        end as funnel_stage
    from with_extracted_fields

),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['wcp.utm_source',
                                'wcp.marketing_program',
                                'wcp.campaign_join_key']
                              ) }} as unique_key,
        wcp.campaign_id,
        wcp.campaign_join_key,

        -- Strings
        wcp.utm_source,
        wcp.marketing_program,
        wcp.marketing_team,
        wcp.campaign_name,
        wcp.geo_info,
        wcp.campaign_group,
        wcp.campaign_type,
        wcp.vendor,
        wcp.ad_type,
        wcp.campaign_details,
        wcp.campaign_category,
        wcp.company_size,
        wcp.region,
        wcp.tier,
        wcp.country_code,
        wcp.audience,
        wcp.targeting,
        wcp.other_details,
        wcp.deel_region,
        wcp.segment,
        wcp.funnel_stage,
        coalesce(bu.business_unit, 'no_business_unit_attributed') as business_unit,
        coalesce(bu.primary_product_code, 'no_primary_product_attributed') as primary_product_code,

        -- Booleans
        wcp.is_searchbrand_type,
        wcp.is_abm_campaign,
        iff(
            wcp.utm_source in ('facebook', 'linkedin', 'tiktok', 'quora', 'peoplemanagingpeople', 'mvf-global', 'capterra')
            or mi.platform_source is not null, 1, 0
        ) as has_utm_content,

        -- Timestamps
        wcp.created_at,
        wcp.last_seen_at

    from with_campaign_params as wcp
        left join business_units as bu
            on wcp.campaign_category = bu.domain_product_name
        left join manual_inputs as mi
            on wcp.utm_source = mi.platform_source
)

select * from final
