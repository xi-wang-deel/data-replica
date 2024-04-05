-- stg_deel_public__advances.sql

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
        id as advance_id,
        root_advance_id,
        profileid as profile_id,
        contractid as contract_id,
        automationruleid as automation_rule_id,

        -- Strings
        status,
        approvalrequiredreason as approval_required_reason,
        limit_version,
        tos_version,
        exchange_currency,
        case
            when advanceamount < 50 then '1. 0-49'
            when advanceamount < 335 then '2. 50-334'
            when advanceamount <= 500 then '3. 335-500'
            when advanceamount <= 1000 then '4. 501-1000'
            when advanceamount <= 1500 then '5. 1001-1500'
            when advanceamount <= 2500 then '6. 1501-2500'
            when advanceamount <= 3000 then '7. 2501-3000'
            when advanceamount <= 4000 then '8. 3001-4000'
            else '9. 4001+'
        end as advance_amount_bucket,
        -- Numerics
        limit_amount,
        purchasedamount as purchased_amount,
        advanceamount as advance_amount,
        discountrate as discount_rate,
        discountamount as discount_amount,
        exchange_amount,
        exchange_rate,

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        agreedat as agreed_at,
        pendingat as pending_at,
        approvedat as approved_at,
        settledat as settled_at,
        declinedat as declined_at,
        duedate as due_date,
        createdat as created_at,
        updatedat as updated_at,
        _fivetran_synced

        -- Semi-structured data
    from {{ source('deel_public', 'advances') }}
    where
        -- we want to also keep "new" deleted records for metrics tracking
        (_fivetran_deleted = false or status = 'new')
        and {{ filter_out_test_profile_id('profileid') }}
        and {{ filter_out_test_contract_id('contractid') }}
)

select *
from final
