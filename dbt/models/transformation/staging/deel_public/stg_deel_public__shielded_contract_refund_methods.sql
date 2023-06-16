-- stg_deel_public__shielded_contract_refund_methods.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        id as shielded_contract_refund_method_id,
        contract_id,
        refund_client_method_id,
        selected_by_profile_id,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from {{ source('deel_public', 'shielded_contract_refund_methods') }}
    where _fivetran_deleted = false
)

select *
from final
