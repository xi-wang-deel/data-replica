-- stg_zendesk_support_deel__tickets_field_sf_team_size_category.sql

{{ config(
    materialized = 'view',
    schema = 'zendesk_support',
    tags = ['zendesk_support']
) }}

with final as (
    select

        -- IDs
        {{ dbt_utils.generate_surrogate_key(['t.field_id', 't.ticket_id', 't.index']) }} as unique_key,
        t.field_id as sf_team_size_category_id,
        t.ticket_id,

        -- Strings
        t.value,

        -- Numerics
        t.index

        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data

    from {{ source('zendesk_support', 'ticket_field_sf_team_size_category') }} as t
)

select *
from final
