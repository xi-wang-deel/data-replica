{{config({
    "schema": "salesforce",
    "tags": ["attribution_model"]
  })
}}

SELECT *
FROM (
    SELECT
           l.EMAIL AS sf_email,
           l.NAME AS sf_name,
           l.LEAD_SOURCE AS sf_lead_source,
           l.CREATED_DATE AS sf_lead_created_date,
           ROW_NUMBER() OVER (PARTITION BY l.EMAIL ORDER BY l.CREATED_DATE DESC) AS sf_lead_created_date_rank,
           l.FIRST_DEMO_DATE_C AS sf_first_demo_date,
           l.NO_SHOW_DATE_C AS sf_no_show_date,
           l.IS_CONVERTED AS sf_is_converted,
           o.STAGE_NAME AS sf_opp_stage_name,
           CONVERTED_OPPORTUNITY_ID AS opportunity_id
    FROM {{source('salesforce','lead')}} l
    LEFT JOIN {{source('salesforce','opportunity')}} o
        ON l.CONVERTED_OPPORTUNITY_ID = o.ID
    WHERE l.NAME NOT ILIKE '%test%'
        AND EMAIL IS NOT NULL
        AND EMAIL NOT ILIKE '%test%'
        AND l.LEAD_SOURCE = 'Inbound-Deel website'
        AND EMAIL NOT ILIKE '%letsdeel%'
        AND l.FIRST_DEMO_DATE_C IS NOT NULL
    ) tmp
WHERE tmp.sf_lead_created_date_rank = 1
ORDER BY sf_lead_created_date DESC