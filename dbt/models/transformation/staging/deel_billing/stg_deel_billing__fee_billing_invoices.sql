-- stg_deel_billing__fee_billing_invoices.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_billing',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as sequence_id,
        invoice_public_id as invoice_oid,
        fee_billing_setting_id,

        -- Strings
        billing_type,
        cycle_identifier,

        -- Numerics
        json_extract_path_text(metadata, 'EOR_MONTHLY_FEE') as eor_monthly_fee,
        json_extract_path_text(metadata, 'MOBILITY_FEE') as mobility_monthly_fee,
        -- Booleans

        -- Dates
        invoice_issue_date::date as invoice_issue_date,

        -- Timestamps
        created_at::timestamp_ltz as created_at, -- should be LTZ
        updated_at::timestamp_ltz as updated_at, -- should be LTZ
        billed_at::timestamp_ltz as billed_at,   -- should be LTZ

        -- Semi-structured data
        parse_json(exchange_rates::varchar) as exchange_rates

    from
        {{ source('deel_billing_stream', 'fee_billing_invoices') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null

)

select *
from final
