-- stg_deel_public__equity_grant_events

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        id as equity_grant_event_id,
        file_id,
        external_payroll_event_id,
        public_id,
        contract_id,
        client_withholding_tax_invoice_id,
        equity_payroll_cycle_id,
        organization_id,
        tax_jurisdiction as tax_jurisdiction_id,

        -- Strings
        note,
        status,
        payroll_currency,

        plan_currency,
        method_of_tax_coverage,

        -- Numerics
        fx_rate,
        benefit_in_kind_local_currency,
        taxable_gain_or_loss,
        total_taxes_withheld,
        withheld_tax_local_currency,

        -- Dates
        settlement_date,

        -- Timestamps
        created_at,
        processed_at,
        updated_at

    from {{ source('deel_public', 'equity_grant_events') }}
    where _fivetran_deleted = false
)

select *
from final
