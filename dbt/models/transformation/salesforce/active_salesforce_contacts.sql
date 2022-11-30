{{ config({
    "schema": "salesforce",
    "tags": ["salesforce"]
  })
}}

with opportunity as (
    select
        contact_id,
        id as opportunity_id,
        stage_name,
        account_id as opp_account_id
    from --raw.salesforce.opportunity
        {{ source('salesforce','opportunity') }}
    qualify row_number() over (partition by contact_id order by created_date) = 1
)

select
    c.id as contact_id,
    c.account_id,
    c.created_date,
    c.name as contact_name,
    c.email as contact_email,
    c.title,
    c.mailing_country as contact_country,
    c.phone as phone_number,
    c.owner_id,
    c.sdr_owner_c as sdr_owner,
    coalesce(ifcc.map_to, 'Unknown') as country_code,
    co.name as country_name,
    coalesce(cu.region_c, co.deel_region, 'Unknown') as account_region,
    c.company_size_c as company_size,
    c.lead_source,
    iff(c.lead_source_detail_c is null, 'not-set', c.lead_source_detail_c) as lead_source_details,
    iff(c.lead_source_asset_c is null, 'not-set', c.lead_source_asset_c) as lead_source_asset,
    c.partner_lead_source_c as partner_ref_code,
    c.inbound_product_interest_c as inbound_product_interest,
    c.utm_campaign_c as sfdc_campaign,
    c.hubspot_id_c as hubspot_id,
    c.first_demo_date_c as first_demo_date,
    c.contact_source_c as contact_source,
    c.of_scheduled_demos_c as of_scheduled_demos,
    c.of_completed_demos_c as of_completed_demos,
    c.heap_id_c as heap_user_id,
    o.stage_name as opp_stage_name,
    o.opportunity_id,
    o.opp_account_id,
    max(date(get(u.lastlogindata, 'google'))) as last_login_google,
    max(date(get(u.lastlogindata, 'password'))) as last_login_password,
    max(date(get(u.lastlogindata, 'totp'))) as last_login_totp,
    max(date(greatest(
    coalesce(get(u.lastlogindata, 'google'),
    get(u.lastlogindata, 'password'),
    get(u.lastlogindata, 'totp')),
    coalesce(get(u.lastlogindata, 'password'),
    get(u.lastlogindata, 'totp'),
    get(u.lastlogindata, 'google')),
    coalesce(get(u.lastlogindata, 'totp'),
        get(u.lastlogindata, 'google'),
        get(u.lastlogindata, 'password'))
        ))) as last_login
from --raw.salesforce.contact c
    {{ source('salesforce','contact') }} as c
left join opportunity o
    on c.id = o.contact_id
left join --transformation.dbt_cleaning_inputs.input_for_clean_countries ifcc
    {{ ref('input_for_clean_countries') }} ifcc
    on lower(ifcc.map_from) = lower(c.mailing_country)
left join --analytics.dbt.dim_country as co
        {{ ref('dim_country') }} as co
    on co.alpha_2 = ifcc.map_to
left join --raw.salesforce.user as cu
        {{ source('salesforce','user') }} as cu
    on cu.id = c.owner_id
    and cu.region_c in ('LATAM')
left join --raw.deel_public.users as u
        {{ source('deel_public','users') }} as u
    on c.email = u.normalizedemail
where c.name not ilike '%test%'
    and c.email not ilike '%test%'
    and c.email not ilike '%deel%'
group by 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29



