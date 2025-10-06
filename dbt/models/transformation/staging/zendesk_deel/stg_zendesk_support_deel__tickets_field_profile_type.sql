-- stg_zendesk_support_deel__tickets_field_profile_type

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select

        -- IDs
        {{ dbt_utils.generate_surrogate_key(['t.field_id', 't.ticket_id', 't.index']) }} as unique_key,
        t.field_id as profile_type_id,
        t.ticket_id,

        -- Strings
        t.value,

        -- Numerics
        t.index

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

    from {{ source('zendesk_support', 'ticket_field_profile_type') }} as t
)

select *
from final
