{{config({
    "schema": "prep_salesforce"
  })
}}

SELECT *
FROM (
    SELECT
           EMAIL AS sf_email,
           NAME AS sf_name,
           LEAD_SOURCE AS sf_lead_source,
           CREATED_DATE AS sf_lead_created_date,
           ROW_NUMBER() OVER (PARTITION BY EMAIL ORDER BY CREATED_DATE DESC) AS sf_lead_created_date_rank,
           FIRST_DEMO_DATE_C AS sf_first_demo_date,
           NO_SHOW_DATE_C AS sf_no_show_date,
           IS_CONVERTED AS sf_is_converted,
           CONVERTED_OPPORTUNITY_ID AS opportunity_id
    FROM RAW.SALESFORCE.LEAD
    WHERE NAME NOT ILIKE '%test%'
        AND EMAIL IS NOT NULL
        AND EMAIL NOT ILIKE '%test%'
        AND LEAD_SOURCE = 'Inbound-Deel website'
        AND EMAIL NOT ILIKE '%letsdeel%'
        AND FIRST_DEMO_DATE_C IS NOT NULL
    ) tmp
WHERE tmp.sf_lead_created_date_rank = 1
ORDER BY sf_lead_created_date DESC