-- stg_zendesk_support_deel__ticket_macro_reference.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select
        id      as ticket_macro_reference_id,
        macro_id,
        created as created_at
    from {{ source('zendesk_support', 'ticket_macro_reference') }}
)

select *
from final
