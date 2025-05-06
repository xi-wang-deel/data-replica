-- stg_winn_ai__conversations.sql

{{ config(
    materialized = 'view',
    schema = 'winn_ai_deel',
    tags = ['daily']
) }}

with final as (
    select
        id as conversation_id,
        adoption,
        crm_updated_objects,

    from {{ source('winn_ai', 'winnai_conversations') }}
)

select *
from final
