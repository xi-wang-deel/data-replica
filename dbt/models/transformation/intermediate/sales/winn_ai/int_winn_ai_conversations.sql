-- int_winn_ai_conversations.sql

{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = ['daily']
) }}

with final as (
    select distinct
        conversation_id,
        adoption
    from {{ ref('stg_winn_ai__conversations') }}
)

select *
from final
