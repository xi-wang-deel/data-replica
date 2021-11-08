{{config({
    "schema": "salesforce",
    "tags": ["attribution_model","salesforce"]
  })
}}

select
    l.id as lead_id,
    l.owner_id as lead_owner,
    l.sdr_owner_user_c as lead_sdr,
    l.EMAIL AS lead_email,
    l.NAME AS lead_name,
    l.industry as industry,
    l.title as job_title,
    coalesce(ifcc.map_to, 'Unknown') as lead_country_code, --l.COUNTRY as country, -- TO DISCUSS
    l.no_of_contractors_c as no_of_contractors, -- TO DISCUSS // AFAIK Kevin to clean
    l.status as status, -- TO DISCUSS // looks cleaned
    l.unqualified_sub_reason_c as unqualified_reason, -- TO DISCUSS // looks cleaned
    l.LEAD_SOURCE AS lead_source, -- TO DISCUSS
    l.PARTNER_LEAD_SOURCE_C as partner_ref_code,
    l.CREATED_DATE AS lead_created_date,
    l.FIRST_DEMO_DATE_C AS first_demo_date,
    l.NO_SHOW_DATE_C AS no_show_date, -- TO DISCUSS
    l.IS_CONVERTED AS is_converted,
    l.converted_date as converted_date,
    o.STAGE_NAME AS opp_stage_name,
    l.CONVERTED_OPPORTUNITY_ID AS opportunity_id
from {{source('salesforce','lead')}} as l
left join {{source('salesforce','opportunity')}} as o
    on l.CONVERTED_OPPORTUNITY_ID = o.ID
left join {{ref('input_for_clean_countries')}} ifcc
    on lower(ifcc.map_from) = lower(l.COUNTRY)
where l.NAME not ilike '%test%'
    and email is not null
    and email not ilike '%test%'
    and email not ilike '%letsdeel%'
    and l.LEAD_SOURCE != 'EOR - CSM Assignment'
    --AND l.FIRST_DEMO_DATE_C IS NOT NULL
    and l.IS_DELETED = False
qualify row_number() over (partition by l.EMAIL order by l.CREATED_DATE desc) = 1