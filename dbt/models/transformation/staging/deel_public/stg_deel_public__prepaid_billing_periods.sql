-- stg_deel_public__prepaid_billing_periods.sql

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
        id::int as prepaid_billing_period_id,
        prepaid_billing_client_contract_id::int as prepaid_billing_client_contract_id,
        invoice_id::int as invoice_id,

        -- Numerics
        amount,

        -- Dates
        start_date::date as start_date,
        end_date::date as end_date,
        invoice_issue_date::date as invoice_issue_date,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        funded_at::timestamp_tz as funded_at

    from {{ source('deel_public', 'prepaid_billing_periods') }}
    where not _fivetran_deleted
)

select *
from final
