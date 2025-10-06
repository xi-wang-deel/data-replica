-- stg_zendesk_support_deel__tickets_form_history.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select

        -- IDs
        t.id as form_id,
        {{ dbt_utils.generate_surrogate_key(['t.id', 't.updated_at']) }} as unique_key,

        -- Strings
        iff(t.name in ('Employee Experience', 'HR Experience'), 'HR Experience', t.name) as name,
        t.display_name,

        -- Numerics

        -- Booleans
        t.end_user_visible as is_end_user_visible,
        t.active as is_active,

        -- Dates

        -- Timestamps
        t.updated_at::timestamp_tz as updated_at,
        t.created_at::timestamp_tz as created_at

        -- Semi-structured data

    from {{ source('zendesk_support', 'ticket_form_history') }} as t
)

select *
from final
