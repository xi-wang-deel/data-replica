-- stg_deel_treasury__funding_tasks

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
        id as funding_tasks_id,
        financial_account_id,
        transfer_id,
        deel_legal_entity_id,
        payout_package_id,

        -- Strings
        country_code,
        funding_status,
        funding_type,
        payout_type,
        product,

        -- Numerics
        amount_total,
        amount_paid,
        external_funded_amount,
        funded_amount,
        funding_amount,
        buffer_percent,
        funded_amount,
        external_funded_amount,
        previous_month_salaries_total,
        previous_month_liabilities_total,

        -- Booleans
        mark_as_funded,

        -- Dates
        cycle as cycle_at,
        due_at,
        payout_executing_at,
        external_funded_at,

        -- Timestamps
        created_at,
        updated_at

        -- Semi-structured data
    from
        {{ source('deel_treasury', 'funding_tasks') }}
    where
        not _fivetran_deleted
)

select * from final
