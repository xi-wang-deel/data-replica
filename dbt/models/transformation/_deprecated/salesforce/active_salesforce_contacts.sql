{{ config(
    schema = 'salesforce',
    tags = ['salesforce'],
    enabled = false
  )
}}

with account_contact_opp_base as (
select
    a.id as account_id,
    a.created_date as account_created_date,
    c.id as contact_id,
    c.created_date as contact_created_date,
    o.id as opportunity_id,
    o.created_date as opp_created_date,
    o.stage_name as opp_stage_name,
    case when o.id is null then null
         when o.stage_name = 'Closed Won' then 10
         when o.stage_name = 'Closed Lost' then 9
         when o.stage_name = 'Onboarding' then 8
         when o.stage_name = 'Mutual Agreement' then 7
         when o.stage_name = 'Proposal \\ Negotiation' then 6
         when o.stage_name = 'Evaluation' then 5
         when o.stage_name = 'Sales Qualified' then 4
         when o.stage_name = 'Pre-Qualification' then 3
         when o.stage_name = 'Interest' then 2
    else 1 end as opp_stage_level,
    o.sales_qualified_date_c as sales_qualified_date,
    o.type as opp_type
from --raw.salesforce.account a
    {{ source('salesforce','account') }} as a
left join --raw.salesforce.contact c
    {{ source('salesforce','contact') }} as c
    on c.account_id = a.id
left join --raw.salesforce.opportunity o
    {{ source('salesforce','opportunity') }} as o
    on o.account_id = a.id
),

max_opp_level as (select *
from account_contact_opp_base
    qualify opp_stage_level = max(opp_stage_level) over (partition by account_id) or opportunity_id is null
),

first_opp as (select *
from max_opp_level
    qualify opp_created_date = min(opp_created_date) over (partition by account_id) or opportunity_id is null
),

leads as (
    select
        id,
        converted_contact_id,
        created_date
    from {{ source('salesforce', 'lead') }}
    qualify row_number() over (partition by converted_contact_id order by created_date desc) = 1
)

select
    c.id as contact_id,
    c.account_id,
    l.id,
    c.created_date,
    l.created_date as lead_created_date,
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
    c.utm_campaign_c as sfdc_utm_campaign,
    c.hubspot_id_c as hubspot_id,
    c.first_demo_date_c as first_demo_date,
    c.contact_source_c as contact_source,
    c.of_scheduled_demos_c as of_scheduled_demos,
    c.of_completed_demos_c as of_completed_demos,
    c.heap_id_c as heap_user_id,
    o.opp_stage_name,
    o.opportunity_id,
    o.account_id as opp_account_id,
    o.opp_created_date,
    c.contact_status_c as contact_status,
    o.sales_qualified_date,
    o.opp_type,
    iff(c.meeting_type_cp_c = 'HRIS - Inbound Demo' or e.id is not null, true, false) as has_hr_demo,
    c.no_show_cp_c as is_no_show,
    max(date(get(u.lastlogindata, 'google'))) as last_login_google,
    max(date(get(u.lastlogindata, 'password'))) as last_login_password,
    max(date(get(u.lastlogindata, 'totp'))) as last_login_totp,
    max(date(greatest(coalesce(get(u.lastlogindata, 'google'),get(u.lastlogindata, 'password'),get(u.lastlogindata, 'totp')),
                        coalesce(get(u.lastlogindata, 'password'),get(u.lastlogindata, 'totp'),get(u.lastlogindata, 'google')),
                        coalesce(get(u.lastlogindata, 'totp'),get(u.lastlogindata, 'google'),get(u.lastlogindata, 'password'))
        ))) as last_login
from --raw.salesforce.contact c
    {{ source('salesforce','contact') }} as c
left join first_opp o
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
left join --raw.salesforce.event e
    {{ source('salesforce','event') }} as e
    on e.who_id = c.id
    and e.inbound_product_interest_c = 'HRIS'
    and e.activity_date_time::date >= '2023-01-22'
    and e.type = 'Demo'
    and e.is_deleted = false
left join --raw.salesforce.lead o
    leads l on c.id = l.converted_contact_id
where c.name not ilike '%test%'
    and c.email not ilike '%test%'
    and c.email not ilike '%deel%'
    and c.is_deleted = false
{{ dbt_utils.group_by(n=37) }}
