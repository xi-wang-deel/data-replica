-- stg_deel_public__prepaid_billing_client_contracts.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id::int as prepaid_billing_client_contract_id,
        organization_id::int as organization_id,
        invoice_id::int as invoice_id,
        client_billing_entity_id::int as client_billing_entity_id,

        -- Strings
        contract_pdf_url::varchar(1000) as contract_pdf_url,
        currency::varchar(4) as currency,
        status,
        billing_frequency,
        sync_reference,
        trim(superseding_sync_reference, ' ,') as superseding_sync_reference,
        creation_method,

        -- Numerics
        prepaid_amount_total::number(16, 2) as prepaid_amount_total,
        amount_granted::number(10, 2) as amount_granted,
        loyalty_credits::number(10, 2) as loyalty_credits,
        partner_credits::number(10, 2) as partner_credits,
        auto_renewal_opt_out_days::int as auto_renewal_opt_out_days,
        credit_rollover_percent / 100 as credit_rollover_percent,
        case
            when billing_frequency = 'MONTHLY' then 12
            when billing_frequency = 'QUARTERLY' then 4
            when billing_frequency = 'SEMIANNUALLY' then 2
            when billing_frequency = 'ANNUALLY' then 1
        end as invoices_per_year,

        -- Booleans
        is_superseding,
        has_auto_renewal,
        has_credit_rollover,

        -- Dates
        start_date::timestamp_tz as start_date,
        end_date::timestamp_tz as end_date,
        iff(has_auto_renewal = true, dateadd(day, -1 * auto_renewal_opt_out_days, end_date)::date, null) as auto_renewal_opt_out_date,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        canceled_at::timestamp_tz as canceled_at,
        updated_at::timestamp_tz as updated_at

        -- Semi structured data
    from {{ source('deel_public', 'prepaid_billing_client_contracts') }}
    where not _fivetran_deleted
)

select *
from final
