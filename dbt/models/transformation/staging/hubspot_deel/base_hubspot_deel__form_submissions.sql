-- base_hubspot_deel__form_submissions

{{
  config(
    materialized = 'table',
    schema = 'hubspot_deel',
    tags = ['salesforce']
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
        fs.*
    from form_submissions as fs
        inner join form_submissions_to_contacts as foc
            on fs.form_submission_id = foc.form_submission_id
    -- flag genuine form submissions from the updates on submitted forms- not applied to content downlaads
    qualify
        iff(
            fs.lead_source_detail = 'gated content',
            1,
            row_number() over (partition by foc.hubspot_id, fs.form_id, fs.form_submitted_at::date, fs.cq_req_id order by fs.form_submitted_at)
        ) = 1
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
        case
            {% for name, code in primary_product_mapping.items() %}
                when poi.value::varchar = '{{ name }}' then '{{ code }}'
            {% endfor %}
            else poi.value::varchar
        end as primary_product_code_of_interest,

        -- Timestamps
        c.form_submitted_at

    from cleaned as c
        -- decompose products_of_interest into elements to map to primary product code
        left join lateral flatten(input => split(coalesce(c.products_of_interest, ''), ';')) as poi
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['pm.hubspot_id', 'pm.form_id', 'pm.form_submitted_at']) }} as unique_key,
        pm.* exclude (primary_product_code_of_interest),
        f.form_name,
        case
            when f.form_name like any ('%demo%', '%deel immigration%') then 'Demo Request'
            when f.form_name = 'partners form' then 'Partner Demo Request'
            when f.form_name like '%download%' then 'Marketing Content'
            when f.form_name like any ('universal webinar form%', 'event registration form%') then 'Event'
        end as campaign_type,
        -- re-compose products of interest with primary product codes
        nullif(listagg(pm.primary_product_code_of_interest, ';'), '') as primary_products_of_interest
    from products_mapped as pm
        inner join forms as f
            on pm.form_id = f.form_id
    group by all
)

select * from final
