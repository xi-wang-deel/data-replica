-- stg_deel_treasury__sweep_payroll_automation_rules

{{
  config(
    materialized = 'view',
    schema = 'deel_treasury',
    tags = ['hourly']
  )
}}


with final as (
    select
        -- IDs
        id as sweep_payroll_automation_rules_id,
        financial_account_id,
        creator_id,

        -- Strings
        name,
        status,
        payout_type,
        rule_type,
        rule_method,
        product,
        due_date,
        transfer_type,
        authorization,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from
        {{ source('deel_treasury', 'sweep_payroll_automation_rules') }}
    where _fivetran_deleted = false
)

select * from final
