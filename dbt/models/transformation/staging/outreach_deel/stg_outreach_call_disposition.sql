-- stg_outreach_call_disposition
{{ config(
    materialized = 'table',
    schema = 'outreach_deel',
    tags = ['daily']
) }}

select
    id as call_disposition_id,
    name as call_disposition,
    outcome as call_outcome
from {{ source('outreach', 'call_disposition') }}
where _fivetran_deleted = false
