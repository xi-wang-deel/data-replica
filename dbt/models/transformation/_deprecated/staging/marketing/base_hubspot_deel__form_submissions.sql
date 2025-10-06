-- base_hubspot_deel__form_submissions

{{
  config(
    materialized = 'table',
    schema = 'hubspot_deel',
    tags = ['salesforce'],
    enabled = False
  )
}}

{% set primary_product_mapping = {
    'deel it': 'it',
    'deel engage': 'eng',
    'immigration': 'mob',
    'recruitment': 'eor',
    'us payroll': 'usp'
} %}

with form_submissions as (
    select * from {{ ref('stg_hubspot_deel__form_submissions') }}
    -- Filter out dirty events from the future, so that they don't throw off max(event_at) in the next step
    where form_submitted_at::date <= current_date
),

form_submissions_to_contacts as (
    select * from {{ ref('stg_hubspot_deel__form_submissions_to_contacts') }}
),

forms as (
    select * from {{ ref('stg_hubspot_deel__forms') }}
),

-- clean genuine form submissions from the updates on submitted forms  
cleaned as (
    select
        foc.hubspot_id,
        fs.*,
        iff(fs.lead_source_detail = 'gated content', fs.page_url, fs.cq_req_id) as dedup_key
    from form_submissions as fs
        inner join form_submissions_to_contacts as foc
            on fs.form_submission_id = foc.form_submission_id
    -- flag genuine form submissions from the updates on submitted forms- not applied to content downlaads
    qualify
        row_number() over (partition by foc.hubspot_id, fs.form_id, fs.form_submitted_at::date, dedup_key order by fs.form_submitted_at) = 1
),

products_mapped as (
    select
        -- IDs
        c.hubspot_id,
        c.form_submission_id,
        c.form_id,

        -- Strings
        c.utm_campaign,
        c.utm_medium,
        c.utm_source,
        c.utm_content,
        c.utm_term,
        c.utm_place,
        c.funnel_type,
        c.lead_source_detail,
        c.lead_source_detail_v2,
        coalesce(nullif(c.lead_source_detail, 'standard'), c.lead_source_detail_v2) as lead_source_detail_enriched,
        c.partner_lead_source,
        c.email,
        c.page_url,
        c.page_url_struct,
        c.page_host,
        c.page_path,
        c.campaign_name,
        c.content_name,
        c.growth_tool_name,
        {% for i in range(primary_product_mapping|length) %}
        replace({% endfor %}c.products_of_interest -- noqa
        {% for key, value in primary_product_mapping.items() %}, '{{ key }}', '{{ value }}')
        {% endfor %} as products_of_interest,
        f.form_name,

        -- Timestamps
        c.form_submitted_at
    from cleaned as c
        inner join forms as f
            on c.form_id = f.form_id
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['hubspot_id', 'form_id', 'form_submitted_at']) }} as unique_key,
        *
    from products_mapped
)

select * from final
