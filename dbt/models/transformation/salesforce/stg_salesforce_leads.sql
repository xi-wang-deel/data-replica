{{config({
    "schema": "salesforce",
    "tags": ["attribution_model","salesforce"]
  })
}}

SELECT
    l.id as lead_id,
    l.EMAIL AS lead_email,
    l.NAME AS lead_name,
    l.COUNTRY as lead_country, -- TO DISCUSS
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
    l.CONVERTED_OPPORTUNITY_ID AS opportunity_id
FROM {{source('salesforce','lead')}} as l
WHERE l.NAME NOT ILIKE '%test%'
    AND EMAIL IS NOT NULL
    AND EMAIL NOT ILIKE '%test%'
    AND l.LEAD_SOURCE != 'EOR - CSM Assignment'
    AND EMAIL NOT ILIKE '%letsdeel%'
    --AND l.FIRST_DEMO_DATE_C IS NOT NULL
    AND l.IS_DELETED = False
QUALIFY ROW_NUMBER() OVER (PARTITION BY l.EMAIL ORDER BY l.CREATED_DATE DESC) = 1