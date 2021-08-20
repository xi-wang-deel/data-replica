{{config({
    "schema": "attribution",
    "tags": ["attribution_model"]
  })
}}

WITH stg_salesforce_leads AS(
    SELECT *
    --FROM TRANSFORMATION.DBT_SALESFORCE.STG_SALESFORCE_INBOUND_LEADS
    FROM {{ref('stg_salesforce_leads')}}
),

channels_before_submission AS (
    SELECT *
    --FROM TRANSFORMATION.DBT_HEAP.CHANNELS_BEFORE_SUBMISSION
    FROM {{ref('channels_before_submission')}}
),

final AS(
    SELECT *
    FROM stg_salesforce_leads sf
    JOIN channels_before_submission h ON sf.SF_EMAIL = h.WORK_EMAIL
    WHERE sf.sf_lead_source = 'Inbound-Deel website'
)

SELECT *
FROM final
