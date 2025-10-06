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
        "_meta/op" = 'd' as _fivetran_deleted,
        _record_merged_at::timestamp_tz as _fivetran_synced
    from
        {{ source('deel_public_stream', 'depositaccruals') }}
    where
        "_meta/op" != 'd'
)

select *
from final
