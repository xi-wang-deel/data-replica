-- stg_deel_treasury__sweep_contractor_automation_rules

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
        id as sweep_contractor_automation_rules_id,
        contractor_financial_account_id,
        funding_financial_account_id,
        creator_id,

        -- Strings
        name,
        status,
        threshold_type,
        due_date,
        authorization,

        -- Numerics
        threshold_value,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data

    from
        {{ source('deel_treasury', 'sweep_contractor_automation_rules') }}
    where _fivetran_deleted = false
)

select * from final
