-- stg_deel_public__payrolls.sql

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
        id as payroll_id,
        eorcontractid as eor_contract_id,
        paymentcycleid as payment_cycle_id,
        modifieruserid as amendment_user_id,

        -- Strings
        status,
        "START" as start_at,
        lock,
        end as ends_at,

        -- Numerics
        netpayment as net_payment,

        -- Booleans
        amended as is_amended,

        -- Timestamps
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at

        -- Semi structured data

    from {{ source('deel_public', 'payrolls') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final

