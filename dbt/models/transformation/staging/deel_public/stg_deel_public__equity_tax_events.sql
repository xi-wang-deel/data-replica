-- stg_deel_public__equity_tax_events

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
        id as equity_tax_event_id,
        organization_id,
        equity_grant_event_id,
        equity_exercise_request_id,
        equity_grant_id,
        contract_id,

        -- Strings
        plan_currency,
        tax_jurisdiction,
        method_of_tax_coverage,
        note,
        verification_status,
        payroll_currency,
        source,

        -- Numerics
        gross_value,
        total_exercise_price,
        transaction_fees,
        quantity_exercised_or_released,
        quantity_remaining,
        unit_fmv,
        tax_rate,
        fx_rate,
        sale_price,
        benefit_in_kind_local_currency,
        quantity_withheld_or_sold,
        taxable_gain_or_loss,
        exercise_price,
        withheld_tax_local_currency,
        total_taxes_withheld,
        created_by,

        -- Booleans
        archived as is_archived,

        -- Dates
        event_date,
        settlement_date,

        -- Timestamps
        archived_at,
        created_at,
        updated_at,
        sent_for_processing_at

    from {{ source('deel_public', 'equity_tax_events') }}
    where _fivetran_deleted = false
)

select *
from final
