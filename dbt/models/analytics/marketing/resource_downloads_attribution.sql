{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["attribution_model"]
) }}

with hubpost_with_heap as (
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
        iff(cbd.channel_first_touch is null,
            iff(dfs.gated_asset in ('State Of Global Hiring 2021', 'Estado Contratacion Global 2021'),
                'n/a',
                'other'),
            cbd.channel_first_touch) as channel_first_touch,
        iff(cbd.channel_last_touch is null,
            iff(dfs.gated_asset in ('State Of Global Hiring 2021', 'Estado Contratacion Global 2021'),
                'n/a',
                'other'),
            cbd.channel_last_touch) as channel_last_touch,
        cbd.campaign_first_touch,
        cbd.campaign_last_touch,
        cbd.ad_first_touch,
        cbd.ad_last_touch,
        cbd.keyword_first_touch,
        cbd.keyword_last_touch,
        cbd.country_first_touch,
        cbd.country_last_touch,
        iff(coalesce(cbd.country_first_touch, 'empty') = coalesce(cbd.country_last_touch, 'empty')
                and coalesce(cbd.channel_first_touch, 'empty') = coalesce(cbd.channel_last_touch, 'empty')
                and coalesce(cbd.campaign_first_touch, 'empty') = coalesce(cbd.campaign_last_touch, 'empty')
                and coalesce(cbd.ad_first_touch, 'empty') = coalesce(cbd.ad_last_touch, 'empty')
                and coalesce(cbd.keyword_first_touch, 'empty') = coalesce(cbd.keyword_last_touch, 'empty'), 0, 1) as to_split
    from
        {{ ref('base_download_form_submissions') }} as dfs
            left join {{ ref('channels_before_download') }} as cbd
            on dfs.contact_email = cbd.email
                and dfs.page_url = cbd.gated_asset_path
)

select
    hubpost_with_heap.conversion_id,
    hubpost_with_heap.contact_id,
    hubpost_with_heap.contact_email,
    hubpost_with_heap.contact_phone,
    hubpost_with_heap.hubspot_lastest_source,
    hubpost_with_heap.contact_headquarters,
    hubpost_with_heap.contact_details,
    hubpost_with_heap.contact_company,
    hubpost_with_heap.submitted_at,
    hubpost_with_heap.title,
    hubpost_with_heap.form_id,
    hubpost_with_heap.portal_id,
    hubpost_with_heap.page_url,
    hubpost_with_heap.gated_asset,
    hubpost_with_heap.language_variant,
    hubpost_with_heap.is_heap_joined,
    hubpost_with_heap.channel_first_touch as channel,
    hubpost_with_heap.campaign_first_touch as campaign,
    hubpost_with_heap.ad_first_touch as ad,
    hubpost_with_heap.keyword_first_touch as keyword,
    hubpost_with_heap.country_first_touch as country_heap,
    1 as resource_downloaded
from hubpost_with_heap
    where hubpost_with_heap.to_split = 0
union all
select
    hubpost_with_heap.conversion_id,
    hubpost_with_heap.contact_id,
    hubpost_with_heap.contact_email,
    hubpost_with_heap.contact_phone,
    hubpost_with_heap.hubspot_lastest_source,
    hubpost_with_heap.contact_headquarters,
    hubpost_with_heap.contact_details,
    hubpost_with_heap.contact_company,
    hubpost_with_heap.submitted_at,
    hubpost_with_heap.title,
    hubpost_with_heap.form_id,
    hubpost_with_heap.portal_id,
    hubpost_with_heap.page_url,
    hubpost_with_heap.gated_asset,
    hubpost_with_heap.language_variant,
    hubpost_with_heap.is_heap_joined,
    hubpost_with_heap.channel_first_touch as channel,
    hubpost_with_heap.campaign_first_touch as campaign,
    hubpost_with_heap.ad_first_touch as ad,
    hubpost_with_heap.keyword_first_touch as keyword,
    hubpost_with_heap.country_first_touch as country_heap,
    0.5 as resource_downloaded
from hubpost_with_heap
    where hubpost_with_heap.to_split = 1
union all
select
    hubpost_with_heap.conversion_id,
    hubpost_with_heap.contact_id,
    hubpost_with_heap.contact_email,
    hubpost_with_heap.contact_phone,
    hubpost_with_heap.hubspot_lastest_source,
    hubpost_with_heap.contact_headquarters,
    hubpost_with_heap.contact_details,
    hubpost_with_heap.contact_company,
    hubpost_with_heap.submitted_at,
    hubpost_with_heap.title,
    hubpost_with_heap.form_id,
    hubpost_with_heap.portal_id,
    hubpost_with_heap.page_url,
    hubpost_with_heap.gated_asset,
    hubpost_with_heap.language_variant,
    hubpost_with_heap.is_heap_joined,
    hubpost_with_heap.channel_last_touch as channel,
    hubpost_with_heap.campaign_last_touch as campaign,
    hubpost_with_heap.ad_last_touch as ad,
    hubpost_with_heap.keyword_last_touch as keyword,
    hubpost_with_heap.country_last_touch as country_heap,
    0.5 as resource_downloaded
from hubpost_with_heap
    where hubpost_with_heap.to_split = 1



