-- int_marketing_ads

{{ config(
    schema = 'marketing',
    materialized = 'table',
    tags = ['salesforce']
) }}

{% set ad_name_structure = {
    1: 'ad_stage',
    2: 'ad_category',
    3: 'ad_type',
    4: 'ad_details',
    5: 'ad_language',
    }
%}

with business_units as (
    select * from {{ ref('business_unit_campaign_category_mapping') }}
),

paid_platform_ads as (
    select
        platform_source as utm_source,
        marketing_program,
        marketing_team,
        campaign_id::varchar as campaign_id,
        campaign_name,
        campaign_join_key,
        ad_name,
        min(traffic_date) as created_at,
        max(traffic_date) as last_seen_at,
    from {{ ref('int_paid_platforms') }}
    -- Filter to include only "parseable" ads
    where contains(ad_name, '_')
    group by all
),

ads_adjusted as (
    select
        *,
        -- Due to our campaign name generator naming, YouTube campaigns are labeled inconsistently: as YT in Attribution but as Google in Platform.
        -- The platform value is overridden in upstream for consistency, but here it is reverted to its original value to ensure proper cleaning with qualify.
        iff(utm_source = 'youtube', 'google', utm_source) as adjusted_utm_source,
    from paid_platform_ads
),

deduped as (
    select *
    from ads_adjusted
    qualify row_number() over (
        partition by adjusted_utm_source, campaign_join_key, ad_name
        order by last_seen_at desc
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
        ad_name,
        created_at,
        last_seen_at,
        -- extract ad properties from ad_name. replace empty strings from broken names with NULL.
        {% for key, value in ad_name_structure.items() %}
            nullif(split_part(ad_name, '_', {{ key }}), '') as {{ value }}
            {% if not loop.last %}
                ,
            {% endif %}
        {% endfor %}
    from deduped
),

with_ad_params as (
    select
        *,
        -- replace empty strings from broken properties with NULL
        nullif(split_part(ad_details, '-', 1), '') as ad_creative_name,
        nullif(split_part(ad_details, '-', 2), '') as ad_other_details,
        nullif(split_part(ad_details, '-', 3), '') as ad_other_details2,
    from with_extracted_fields

),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['wap.utm_source',
                                'wap.marketing_program',
                                'wap.campaign_join_key',
                                'wap.ad_name']
                              ) }} as unique_key,
        wap.campaign_id,
        wap.campaign_join_key,

        -- Strings
        wap.ad_name,
        wap.utm_source,
        wap.marketing_program,
        wap.marketing_team,
        wap.campaign_name,
        wap.ad_stage,
        wap.ad_category,
        wap.ad_type,
        wap.ad_details,
        wap.ad_language,
        wap.ad_creative_name,
        wap.ad_other_details,
        wap.ad_other_details2,
        coalesce(bu.primary_product_code, 'no_primary_product_attributed') as ad_primary_product_code,
        coalesce(bu.business_unit, 'no_business_unit_attributed') as ad_business_unit,
        case
            when ad_stage in ('consider', 'engage') then
                case
                    when ad_stage = 'consider'
                        and ad_type in ('sponnewsletter', 'contentsynd', 'extleadform', 'docads', 'dis', 'carousel')
                        and contains(ad_name, 'casestudy') = false
                            then 'download'
                    when ad_stage = 'engage'
                        and ad_type in ('sponnewsletter', 'contentsynd', 'extleadform', 'docads')
                            then 'download'
                    when ad_type = 'image' and ad_other_details in ('gatedasset', 'course') then 'download'
                    when ad_type = 'image' and ad_other_details = 'toolkit' then 'toolkit'
                    when ad_type = 'image' and ad_other_details = 'webinar' then 'webinar'
                    else 'traffic' end
        else 'other' end as consider_content_type,

        -- Timestamps
        wap.created_at,
        wap.last_seen_at

    from with_ad_params as wap
        left join business_units as bu
            on wap.ad_category = bu.domain_product_name
)

select * from final
