-- int_hubspot_form_submission_events.sql

{{
  config(
    materialized = 'table',
    schema = 'marketing',
    tags = ['salesforce']
  )
}}

with form_submissions as (
    select
        *,
        case
            when form_name = 'partners form' then 'Partner Demo Request'
            when form_name = 'leadgate growth-tools' then 'Growth Tools'
            when form_name like any ('%demo%', '%deel immigration%') then 'Demo Request'
            when form_name like '%download%' then 'Marketing Content'
        end as form_type    
    from {{ ref('base_hubspot_deel__form_submissions') }}
    where form_type is not null -- filter out forms that are not relevant for the lead scoring
),

funnel_type_mapping_fallback as (
    select * from {{ ref('gated_content_funnel_type_mapping') }}
),

/* ATM missing country hire guide download events, so can't be used as a source
   but as a lookup table for content to funnel type and product code
*/
content_funnel_product_mapping as (
    select
        content_name,
        nullif(listagg(distinct products_of_interest, ';'), '') as products_of_interest
    from {{ ref('stg_hubspot_deel__content_downloads') }}
    where
        content_name is not null
        and products_of_interest is not null
    group by 1
),

growth_tools_product_mapping as (
    select
        growth_tool_name,
        primary_product_codes
    from {{ ref('growth_tools_primary_product_mapping') }}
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
        fs.page_url,
        fs.page_path,
        fs.form_type,
        fs.lead_source_detail,
        fs.lead_source_detail_v2,
        fs.lead_source_detail_enriched,
        fs.content_name,
        -- for gated content pieces, the funnel type is not available in the form submission data as not set in CMS
        coalesce(ftmf.funnel_type, fs.funnel_type) as content_funnel_type,
        case
            when (fs.form_type = 'Demo Request' and fs.partner_lead_source is not null) or fs.form_type = 'Partner Demo Request' then 'partner'
            when fs.form_type = 'Demo Request' and fs.utm_medium = 'sdr' then 'sdr_demo'
            when fs.form_type = 'Demo Request' and fs.utm_source = 'linkedin' and fs.page_host = 'www.linkedin.com' then 'linkedin_demo'
            when fs.form_type = 'Demo Request' then 'demo'
            when fs.form_type = 'Marketing Content' and content_funnel_type in ('bofu', 'mofu', 'tofu') then content_funnel_type
            when fs.form_type = 'Growth Tools' then fs.growth_tool_name
        end as event_category,
        case
            when event_category in ('bofu', 'mofu', 'tofu')
                then 'content_downloaded'
            when event_category in ('demo', 'sdr_demo', 'linkedin_demo', 'partner') or event_category = fs.growth_tool_name
                then 'form_submitted'
        end as event_action,
        iff(event_category in ('bofu', 'mofu', 'tofu'), fs.content_name, fs.form_name) as event_label,
        case
            when event_action = 'form_submitted' then coalesce(fs.products_of_interest, gtpm.primary_product_codes)
            when event_action = 'content_downloaded' then cfpm.products_of_interest
        end as products_of_interest,

        -- Dates
        fs.form_submitted_at::date as event_date,
        
        -- Timestamps
        fs.form_submitted_at as event_at
    from form_submissions as fs
        left join content_funnel_product_mapping as cfpm
            on fs.content_name = cfpm.content_name
        left join funnel_type_mapping_fallback as ftmf
            on fs.content_name = ftmf.content_name
        left join growth_tools_product_mapping as gtpm
            on fs.growth_tool_name = gtpm.growth_tool_name
)

select * from final
