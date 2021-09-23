{{config({
    "schema": "salesforce",
    "tags": ["attribution_model","salesforce"]
  })
}}

SELECT
    l.id as sf_lead_id,
    l.EMAIL AS sf_email,
    l.NAME AS sf_name,
    l.COUNTRY as sf_country, -- TO DISCUSS
    l.no_of_contractors_c as sf_no_of_contractors, -- TO DISCUSS // AFAIK Kevin to clean
    l.status as sf_staus, -- TO DISCUSS // looks cleaned
    l.unqualified_sub_reason_c as sf_unqualified_reson, -- TO DISCUSS // looks cleaned
    l.LEAD_SOURCE AS sf_lead_source, -- TO DISCUSS
    l.PARTNER_LEAD_SOURCE_C as sf_partner_ref_code,
    l.CREATED_DATE AS sf_lead_created_date,
    l.FIRST_DEMO_DATE_C AS sf_first_demo_date,
    l.NO_SHOW_DATE_C AS sf_no_show_date, -- TO DISCUSS
    l.IS_CONVERTED AS sf_is_converted,
    l.converted_date as sf_converted_date,
    o.STAGE_NAME AS sf_opp_stage_name,
    l.CONVERTED_OPPORTUNITY_ID AS opportunity_id
FROM {{source('salesforce','lead')}} as l
LEFT JOIN {{source('salesforce','opportunity')}} as o
    ON l.CONVERTED_OPPORTUNITY_ID = o.ID
WHERE l.NAME NOT ILIKE '%test%'
    AND EMAIL IS NOT NULL
    AND EMAIL NOT ILIKE '%test%'
    AND l.LEAD_SOURCE != 'EOR - CSM Assignment'
    AND EMAIL NOT ILIKE '%letsdeel%'
    --AND l.FIRST_DEMO_DATE_C IS NOT NULL
    AND l.IS_DELETED = False
QUALIFY ROW_NUMBER() OVER (PARTITION BY l.EMAIL ORDER BY l.CREATED_DATE DESC) = 1