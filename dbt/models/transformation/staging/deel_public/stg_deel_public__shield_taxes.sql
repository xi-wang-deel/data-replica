-- stg_deel_public__shield_taxes.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        --  IDs
        id as shield_tax_id,
        contract_id,

        -- Numerics
        prt_value,
        super_value,

        -- Booleans
        is_prt_applicable,
        is_super_applicable,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_public', 'shield_taxes') }}
    where
        _fivetran_deleted = false
)

select *
from final
