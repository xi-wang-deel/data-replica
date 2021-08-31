{{config(
    tags = ["attribution_model"]
)}}

SELECT *
FROM RAW.SALESFORCE.LEAD
WHERE
    LEAD.LEAD_SOURCE IS NULL
    AND MEETING_TYPE_CP_C = 'Inbound Demo'
    AND  created_date = current_date - interval '1 days'