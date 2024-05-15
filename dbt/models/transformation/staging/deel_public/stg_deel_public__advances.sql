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
            when advanceamount < 50 then '01. 0-49'
            when advanceamount < 335 then '02. 50-334'
            when advanceamount <= 500 then '03. 335-500'
            when advanceamount <= 1000 then '04. 501-1000'
            when advanceamount <= 1500 then '05. 1001-1500'
            when advanceamount <= 2500 then '06. 1501-2500'
            when advanceamount <= 3000 then '07. 2501-3000'
            when advanceamount <= 4000 then '08. 3001-4000'
            when advanceamount <= 5000 then '09. 4001-5000'
            when advanceamount <= 6000 then '10. 5001-6000'
            when advanceamount <= 7000 then '11. 6001-7000'
            when advanceamount <= 8000 then '12. 7001-8000'
            when advanceamount <= 9000 then '13. 8001-9000'
            when advanceamount <= 10000 then '14. 9001-10000'
            else '15. 10001+'
        end as advance_amount_bucket,
        origin,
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
