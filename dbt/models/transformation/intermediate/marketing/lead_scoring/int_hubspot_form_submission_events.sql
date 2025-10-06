--- int_hubspot_form_submission_events.sql

{{
  config(
    materialized = 'table',
    schema = 'marketing',
    tags = ['salesforce']
  )
}}

-- only the forms that are tracked in lead scoring
{% set forms_whitelist =
    ('partners form', '%demo%', '%deel immigration%', '%download%', 'leadgate growth-tools', 'whatsapp treble form', 'join the waitlist (ai agent)')
%}

with source_submissions as (
    select * from {{ ref('stg_hubspot_deel__form_submissions') }}
    -- Filter out dirty events from the future, so that they don't throw off max(event_at) in the next step
    where form_submitted_at::date <= current_date
),

form_submissions_to_contacts as (
    select * from {{ ref('stg_hubspot_deel__form_submissions_to_contacts') }}
),

forms as (
    select * from {{ ref('stg_hubspot_deel__forms') }}
    where form_name like any {{ forms_whitelist }}
),

-- clean genuine form submissions from the updates on submitted forms  
base_submissions as (
    select
        foc.hubspot_id,
        fs.*,
        coalesce(nullif(fs.lead_source_detail, 'standard'), fs.lead_source_detail_v2) as lead_source_detail_enriched,
        f.form_name
    from source_submissions as fs
        inner join form_submissions_to_contacts as foc
            on fs.form_submission_id = foc.form_submission_id
        inner join forms as f
            on fs.form_id = f.form_id
    -- flag genuine form submissions from the updates on submitted forms
    qualify
        row_number() over (partition by foc.hubspot_id, fs.form_id, fs.form_submitted_at::date, fs.page_url order by fs.form_submitted_at) = 1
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

form_submissions as (
    select
        -- IDs
        bs.form_submission_id,
        bs.hubspot_id,

        -- Strings
        bs.email,
        bs.utm_campaign,
        bs.utm_medium,
        bs.utm_source,
        bs.utm_content,
        bs.utm_term,
        bs.utm_place,
        bs.campaign_name,
        null as content_name,
        null as content_funnel_type,
        bs.page_url,
        bs.page_path,
        bs.lead_source_detail,
        bs.lead_source_detail_v2,
        bs.lead_source_detail_enriched,
        case
            when bs.form_name = 'leadgate growth-tools' then bs.growth_tool_name
            when bs.form_name = 'whatsapp treble form' then 'whatsapp_direct'
            when bs.form_name = 'join the waitlist (ai agent)' then 'ai_workforce_waitlist'
            when bs.partner_lead_source is not null or bs.form_name = 'partners form' or bs.utm_medium = 'partner-inapp' then 'partner'
            when bs.form_name like ('%deel immigration%') then 'immigration_direct'
            when bs.utm_medium = 'sdr' then 'sdr_outbound'
            when bs.utm_source = 'linkedin' and bs.page_host = 'www.linkedin.com' then 'linkedin_direct'
            else 'website_direct'
        end as event_category,
        'form_submitted' as event_action,
        bs.form_name as event_label,
        null as event_override_attribute,
        null as event_host,
        event_category as event_asset,
        coalesce(bs.products_of_interest, gtpm.primary_product_codes) as products_of_interest,

        -- Dates
        bs.form_submitted_at::date as event_date,

        -- Timestamps
        bs.form_submitted_at as event_at
    from base_submissions as bs
        left join growth_tools_product_mapping as gtpm
            on bs.growth_tool_name = gtpm.growth_tool_name
    where
        bs.form_name like any
        ('partners form', '%demo%', '%deel immigration%', 'leadgate growth-tools', 'whatsapp treble form', 'join the waitlist (ai agent)')
),

content_downloads as (
    select
        -- IDs
        bs.form_submission_id,
        bs.hubspot_id,

        -- Strings
        bs.email,
        bs.utm_campaign,
        bs.utm_medium,
        bs.utm_source,
        bs.utm_content,
        bs.utm_term,
        bs.utm_place,
        bs.campaign_name,
        bs.content_name,
        coalesce(ftmf.funnel_type, bs.funnel_type) as content_funnel_type,
        bs.page_url,
        bs.page_path,
        bs.lead_source_detail,
        bs.lead_source_detail_v2,
        bs.lead_source_detail_enriched,
        case
            when bs.utm_medium = 'partner-inapp' then 'partner_contributed'
            when bs.utm_medium = 'partner' and content_funnel_type is not null
                then 'partner_' || content_funnel_type
            else content_funnel_type
        end as event_category,
        'content_downloaded' as event_action,
        bs.content_name as event_label,
        null as event_override_attribute,
        null as event_host,
        bs.content_name as event_asset,
        cfpm.products_of_interest,

        -- Dates
        bs.form_submitted_at::date as event_date,

        -- Timestamps
        bs.form_submitted_at as event_at
    from base_submissions as bs
        left join content_funnel_product_mapping as cfpm
            on bs.content_name = cfpm.content_name
        left join funnel_type_mapping_fallback as ftmf
            on bs.content_name = ftmf.content_name
    where
        bs.form_name like '%download%'
        and event_category is not null
),

unioned as (
    select * from form_submissions

    union all

    select * from content_downloads
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['hubspot_id', 'event_at']) }} as unique_key,
        *
    from unioned
)

select * from final
