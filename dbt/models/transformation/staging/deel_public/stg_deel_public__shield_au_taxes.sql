-- stg_deel_public__shield_au_taxes.sql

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
        id as shield_au_tax_id,
        hourly_report_id,

        -- Numerics
        prt_amount,
        super_amount,


        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_public', 'shield_au_taxes') }}
    where
        _fivetran_deleted = false
)

select *
from final
