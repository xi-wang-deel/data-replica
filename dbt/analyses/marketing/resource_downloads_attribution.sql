{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"],
    enabled = False
) }}

with hubspot_with_heap as (
    select
        dfs.conversion_id,
        dfs.contact_id,
        dfs.contact_email,
        dfs.contact_phone,
        dfs.hubspot_lastest_source,
        dfs.contact_headquarters,
        dfs.contact_details,
        dfs.contact_company,
        dfs.submitted_at,
        dfs.title,
        dfs.form_id,
        dfs.portal_id,
        dfs.page_url,
        dfs.gated_asset,
        dfs.language_variant,
        iff(cbd.email is not null, 1, 0) as is_heap_joined,
        cbd.time_of_submission,
        case
            when dfs.linkedin_download_camp is not null then 'linkedin'
            else iff(
                cbd.channel_group_first_touch is null,
                iff(
                    dfs.gated_asset in ('State Of Global Hiring 2021', 'Estado Contratacion Global 2021'),
                    'n/a',
                    'other'
                ),
                cbd.channel_group_first_touch
            )
        end as channel_group_first_touch,
        case
            when dfs.linkedin_download_camp is not null then 'linkedin'
            else iff(
                cbd.channel_group_last_touch is null,
                iff(
                    dfs.gated_asset in ('State Of Global Hiring 2021', 'Estado Contratacion Global 2021'),
                    'n/a',
                    'other'
                ),
                cbd.channel_group_last_touch
            )
        end as channel_group_last_touch,
        case
            when dfs.linkedin_download_camp is not null then 'linkedin_paid_ads'
            else iff(
                cbd.channel_first_touch is null,
                iff(
                    dfs.gated_asset in ('State Of Global Hiring 2021', 'Estado Contratacion Global 2021'),
                    'n/a',
                    'other'
                ),
                cbd.channel_first_touch
            )
        end as channel_first_touch,
        case
            when dfs.linkedin_download_camp is not null then 'linkedin_paid_ads'
            else iff(
                cbd.channel_last_touch is null,
                iff(
                    dfs.gated_asset in ('State Of Global Hiring 2021', 'Estado Contratacion Global 2021'),
                    'n/a',
                    'other'
                ),
                cbd.channel_last_touch
            )
        end as channel_last_touch,
        coalesce(cbd.campaign_first_touch, dfs.linkedin_download_camp) as campaign_first_touch,
        coalesce(cbd.campaign_last_touch, dfs.linkedin_download_camp) as campaign_last_touch,
        cbd.ad_first_touch,
        cbd.ad_last_touch,
        cbd.keyword_first_touch,
        cbd.keyword_last_touch,
        cbd.country_first_touch,
        cbd.country_last_touch,
        iff(
            coalesce(cbd.country_first_touch, 'empty') = coalesce(cbd.country_last_touch, 'empty')
            and coalesce(cbd.channel_first_touch, 'empty') = coalesce(cbd.channel_last_touch, 'empty')
            and coalesce(cbd.campaign_first_touch, 'empty') = coalesce(cbd.campaign_last_touch, 'empty')
            and coalesce(cbd.ad_first_touch, 'empty') = coalesce(cbd.ad_last_touch, 'empty')
            and coalesce(cbd.keyword_first_touch, 'empty') = coalesce(cbd.keyword_last_touch, 'empty'), 0, 1
        ) as to_split
    from
        {{ ref('base_download_form_submissions') }} as dfs
        left join {{ ref('channels_before_download') }} as cbd
            on
                dfs.contact_email = cbd.email
                and dfs.page_url = cbd.gated_asset_path
),

unioned as (
    select
        hubspot_with_heap.conversion_id,
        hubspot_with_heap.contact_id,
        hubspot_with_heap.contact_email,
        hubspot_with_heap.contact_phone,
        hubspot_with_heap.hubspot_lastest_source,
        hubspot_with_heap.contact_headquarters,
        hubspot_with_heap.contact_details,
        hubspot_with_heap.contact_company,
        hubspot_with_heap.submitted_at,
        hubspot_with_heap.title,
        hubspot_with_heap.form_id,
        hubspot_with_heap.portal_id,
        hubspot_with_heap.page_url,
        hubspot_with_heap.gated_asset,
        hubspot_with_heap.language_variant,
        hubspot_with_heap.is_heap_joined,
        hubspot_with_heap.channel_group_first_touch as channel_group,
        hubspot_with_heap.channel_first_touch as channel,
        hubspot_with_heap.campaign_first_touch as campaign,
        hubspot_with_heap.ad_first_touch as ad,
        hubspot_with_heap.keyword_first_touch as keyword,
        hubspot_with_heap.country_first_touch as country_heap,
        1 as resource_downloaded
    from hubspot_with_heap
    where hubspot_with_heap.to_split = 0
    union all
    select
        hubspot_with_heap.conversion_id,
        hubspot_with_heap.contact_id,
        hubspot_with_heap.contact_email,
        hubspot_with_heap.contact_phone,
        hubspot_with_heap.hubspot_lastest_source,
        hubspot_with_heap.contact_headquarters,
        hubspot_with_heap.contact_details,
        hubspot_with_heap.contact_company,
        hubspot_with_heap.submitted_at,
        hubspot_with_heap.title,
        hubspot_with_heap.form_id,
        hubspot_with_heap.portal_id,
        hubspot_with_heap.page_url,
        hubspot_with_heap.gated_asset,
        hubspot_with_heap.language_variant,
        hubspot_with_heap.is_heap_joined,
        hubspot_with_heap.channel_group_first_touch as channel_group,
        hubspot_with_heap.channel_first_touch as channel,
        hubspot_with_heap.campaign_first_touch as campaign,
        hubspot_with_heap.ad_first_touch as ad,
        hubspot_with_heap.keyword_first_touch as keyword,
        hubspot_with_heap.country_first_touch as country_heap,
        0.5 as resource_downloaded
    from hubspot_with_heap
    where hubspot_with_heap.to_split = 1
    union all
    select
        hubspot_with_heap.conversion_id,
        hubspot_with_heap.contact_id,
        hubspot_with_heap.contact_email,
        hubspot_with_heap.contact_phone,
        hubspot_with_heap.hubspot_lastest_source,
        hubspot_with_heap.contact_headquarters,
        hubspot_with_heap.contact_details,
        hubspot_with_heap.contact_company,
        hubspot_with_heap.submitted_at,
        hubspot_with_heap.title,
        hubspot_with_heap.form_id,
        hubspot_with_heap.portal_id,
        hubspot_with_heap.page_url,
        hubspot_with_heap.gated_asset,
        hubspot_with_heap.language_variant,
        hubspot_with_heap.is_heap_joined,
        hubspot_with_heap.channel_group_last_touch as channel_group,
        hubspot_with_heap.channel_last_touch as channel,
        hubspot_with_heap.campaign_last_touch as campaign,
        hubspot_with_heap.ad_last_touch as ad,
        hubspot_with_heap.keyword_last_touch as keyword,
        hubspot_with_heap.country_last_touch as country_heap,
        0.5 as resource_downloaded
    from hubspot_with_heap
    where hubspot_with_heap.to_split = 1
)

select
    u.{{ dbt_utils.generate_surrogate_key(['u.conversion_id', 'u.submitted_at', 'u.form_id', 'u.portal_id', 'u.channel',
        'u.campaign', 'u.ad', 'u.keyword', 'u.country_heap']) }}
        as pk,
    u.conversion_id,
    u.contact_id,
    u.contact_email,
    u.contact_phone,
    u.hubspot_lastest_source,
    u.contact_headquarters,
    u.contact_details,
    u.contact_company,
    u.submitted_at,
    u.title,
    u.form_id,
    u.portal_id,
    u.page_url,
    u.gated_asset,
    u.language_variant,
    u.is_heap_joined,
    u.channel_group,
    u.channel,
    u.campaign,
    u.ad,
    u.keyword,
    u.country_heap,
    sum(u.resource_downloaded) as resource_downloaded
from unioned as u
group by 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23
