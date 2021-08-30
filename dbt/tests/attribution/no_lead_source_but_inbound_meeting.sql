{{config(
    tags = ["attribution_model"]
)}}

SELECT *
FROM RAW.SALESFORCE.LEAD
WHERE
    LEAD.LEAD_SOURCE IS NULL
    AND MEETING_TYPE_CP_C = 'Inbound Demo'
    AND CREATED_DATE >= '2021-06-01'   -- TODO only yesterday?