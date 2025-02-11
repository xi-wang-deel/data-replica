-- stg_zendesk_support_deel__ticket_macro.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select
        id          as macro_id,
        title       as macro_title,
        description as macro_description,
        created_at,
        updated_at,
        url         as macro_url,
        active      as is_active
    from {{ source('zendesk_support', 'macro') }}
    )

select *
from final
