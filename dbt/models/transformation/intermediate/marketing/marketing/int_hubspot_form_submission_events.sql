-- int_hubspot_form_submission_events

{{
  config(
    materialized = 'table',
    schema = 'marketing',
    tags = ['salesforce']
  )
}}

with form_submissions as (
    select * from {{ ref('base_hubspot_deel__form_submissions') }}
),

funnel_type_mapping_fallback as (
    select * from {{ ref('gated_content_funnel_type_mapping') }}
),

/* ATM missing country hire guide download events, so can't be used as a source
   but as a lookup table for content to funnel type and product code
*/
content_funnel_product_mapping as (
    select distinct
        content_name,
        funnel_type,
        primary_product_code
    from {{ ref('stg_hubspot_deel__content_downloads') }}
    where
        content_name is not null
        and funnel_type is not null
        and primary_product_code is not null
),

final as (
    select
        -- IDs
        fs.unique_key,
        fs.form_submission_id,
        fs.hubspot_id,

        -- Strings
        fs.email,
        fs.utm_campaign,
        fs.utm_medium,
        fs.utm_source,
        fs.utm_content,
        fs.utm_term,
        fs.utm_place,
        fs.campaign_name,
        fs.campaign_type,
        fs.page_url,
        fs.page_path,
        fs.page_host,
        fs.form_name,
        fs.lead_source_detail,
        fs.lead_source_detail_v2,
        fs.content_name,
        -- for gated content pieces, the funnel type is not available in the form submission data as not set in CMS
        coalesce(fs.funnel_type, cfpm.funnel_type, ftmf.funnel_type) as content_funnel_type,
        case
            when fs.campaign_type = 'Demo Request' and fs.utm_medium = 'sdr' then 'sdr_demo'
            when fs.campaign_type = 'Demo Request' and fs.utm_source = 'linkedin' and fs.page_host = 'www.linkedin.com' then 'linkedin_demo'
            when fs.campaign_type = 'Demo Request' then 'demo'
            when fs.campaign_type = 'Partner Demo Request' then 'partner'
            when fs.campaign_type = 'Marketing Content' and content_funnel_type in ('bofu', 'mofu', 'tofu') then content_funnel_type
        end as event_category,
        case
            when event_category in ('bofu', 'mofu', 'tofu') then 'content_downloaded'
            when event_category in ('demo', 'sdr_demo', 'linkedin_demo', 'partner') then 'form_submitted'
        end as event_action,
        iff(event_category in ('bofu', 'mofu', 'tofu'), fs.content_name, fs.form_name) as event_label,
        case
            when event_action = 'form_submitted' then fs.primary_products_of_interest
            when event_action = 'content_downloaded' then cfpm.primary_product_code
        end as products_of_interest,

        -- Timestamps
        fs.form_submitted_at as event_at
    from form_submissions as fs
        left join content_funnel_product_mapping as cfpm
            on fs.content_name = cfpm.content_name
        left join funnel_type_mapping_fallback as ftmf
            on fs.content_name = ftmf.content_name
    qualify row_number() over (partition by fs.unique_key order by fs.form_submitted_at desc) = 1
)

select * from final
