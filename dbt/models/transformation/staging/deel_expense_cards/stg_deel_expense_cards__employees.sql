-- stg_deel_expense_cards__employees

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
        legal_entity_id,
        profile_id,
        id as employee_id,
        contract_oid,
        granted_access_by_profile_id,

        -- Strings
        status,

        -- Numerics
        max_monthly_budget,

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced,
        approved_at,
        updated_at,
        created_at,
        granted_access_at

        -- Semi-structured data

        -- Other

    from {{ source('cards_expense_cards', 'employees') }}
    where _fivetran_deleted = false
)

select *
from final
