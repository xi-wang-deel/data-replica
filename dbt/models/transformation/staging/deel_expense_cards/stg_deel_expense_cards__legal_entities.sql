-- stg_deel_expense_cards__legal_entities

{{
  config(
    materialized = 'view',
    schema = 'deel_expense_cards',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        id as legal_entity_id,
        organization_id,

        -- Strings
        status,
        tos_version,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced,
        updated_at,
        accepted_tos_at,
        created_at

        -- Semi-structured data

        -- Other

    from {{ source('cards_expense_cards', 'legal_entities') }}
    where _fivetran_deleted = false
)

select *
from final
