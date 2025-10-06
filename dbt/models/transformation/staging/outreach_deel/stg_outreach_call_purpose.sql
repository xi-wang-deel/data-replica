-- stg_outreach_call_purpose
{{ config(
    materialized = 'table',
    schema = 'outreach_deel',
    tags = ['daily']
) }}

select
    id as call_purpose_id,
    name as call_purpose
from {{ source('outreach', 'call_purpose') }}
where _fivetran_deleted = false
