{{ config({
    "schema": "salesforce",
    "tags": ["salesforce"]
  }
) }}

select
    l.id as lead_id,
    l.owner_id as lead_owner,
    l.sdr_owner_user_c as lead_sdr,
    l.email as lead_email,
    l.name as lead_name,
    l.industry as industry,
    l.title as job_title,
    coalesce(ifcc.map_to, 'Unknown') as lead_country_code, --l.COUNTRY as country, -- TO DISCUSS
    c.name as country_name,
    coalesce(cu.region_c, c.deel_region, 'Unknown') as account_region,
    l.no_of_contractors_c as no_of_contractors, -- TO DISCUSS // AFAIK Kevin to clean
    l.company as company_name,
    l.website as company_website,
    l.company_size_c as company_size,
    l.phone as lead_phone_number,
    l.status as status, -- TO DISCUSS // looks cleaned
    l.unqualified_sub_reason_c as unqualified_reason, -- TO DISCUSS // looks cleaned
    l.lead_source as lead_source, -- TO DISCUSS
    iff(l.lead_source_detail_c is null, 'not-set',l.lead_source_detail_c) as lead_source_details,
    iff(l.lead_source_asset_c is null, 'not-set',l.lead_source_asset_c) as lead_source_asset,
    l.partner_lead_source_c as partner_ref_code,
    l.inbound_product_interest_c as inbound_product_interest,
    l.utm_campaign_c as sfdc_campaign,
    l.hubspot_id_c as hubspot_id,
    l.created_date as lead_created_date,
    l.first_demo_date_c as first_demo_date,
    l.no_show_date_c as no_show_date, -- TO DISCUSS
    l.is_converted as is_converted,
    l.converted_date as converted_date,
    o.stage_name as opp_stage_name,
    l.converted_opportunity_id as opportunity_id,
    o.account_id as opp_account_id
from {{ source('salesforce','lead') }} as l
left join {{ source('salesforce','opportunity') }} as o
    on l.converted_opportunity_id = o.id
left join {{ ref('input_for_clean_countries') }} ifcc
    on lower(ifcc.map_from) = lower(l.country)
left join --analytics.dbt.dim_country as c
        {{ ref('dim_country') }} as c
    on c.alpha_2 = ifcc.map_to
left join --raw.salesforce.user as cu
        {{ source('salesforce','user') }} as cu
    on cu.id = l.owner_id
    and cu.region_c in ('LATAM')
where l.name not ilike '%test%'
    and l.email is not null
    and l.email not ilike '%test%'
    and l.email not ilike '%deel%'
    and l.lead_source != 'EOR - CSM Assignment'
    --AND l.FIRST_DEMO_DATE_C IS NOT NULL
qualify row_number() over (partition by l.email order by l.created_date desc) = 1