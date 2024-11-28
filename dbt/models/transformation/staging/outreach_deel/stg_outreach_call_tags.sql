-- stg_outreach_call_tags

{{ config(
    materialized = 'table',
    schema = 'outreach_deel',
    tags = ['daily']
) }}

select
    {{ dbt_utils.generate_surrogate_key(['call_id', 'tag_name']) }} as unique_key,
    call_id as outreach_call_id,
    tag_name
from {{ source('outreach', 'call_tag') }}
