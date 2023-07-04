-- stg_deel_public_eor__deposit_accruals.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Ids
        id as deposit_accrual_id,
        eorcontractid as eor_contract_id,

        -- Strings
        status,
        reference,
        type,

        -- Numerics
        total,
        totalmonths as total_months,
        monthsleft as months_left,

        -- Timestamps
        createdat as created_at,
        updatedat as updated_at,
        _fivetran_deleted,
        _fivetran_synced
    from
        {{ source('deel_public', 'depositaccruals') }}
    where
        _fivetran_deleted = false
)

select *
from final
