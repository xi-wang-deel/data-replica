-- stg_zendesk_support_deel__tickets_field_history.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support'],
) }}

with final as (
    select

        -- IDs
        t.ticket_id,
        t.user_id,
        {{ dbt_utils.generate_surrogate_key(['t.ticket_id', 't.field_name', 't.updated']) }} as unique_key,

        -- Strings
        t.field_name,
        t.value,

        -- Numerics

        -- Booleans
        iff(lead(t.updated) over (partition by t.ticket_id, t.field_name order by t.updated) is null, true, false) as is_update_active,

        -- Dates

        -- Timestamps
        t.updated,
        t._fivetran_synced

        -- Semi-structured data

    from {{ source('zendesk_support', 'ticket_field_history') }} as t
)

select *
from final
