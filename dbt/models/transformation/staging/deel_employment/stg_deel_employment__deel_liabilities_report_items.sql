-- stg_deel_employment__deel_liabilities_report_items.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_employment',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as deel_liability_report_item_id,
        deel_liabilities_report_id as deel_liability_report_id,
        third_party_id,

        -- Strings
        third_party_name,
        third_party_payer,
        reference1,
        reference2,
        beneficiary_reference,

        -- Numerics
        amount,

        -- Booleans
        -- Dates
        due_date::date as liability_item_due_date,

        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at

        -- Semi-structured data

    from {{ source('deel_employment_stream', 'deel_liabilities_report_items') }}
    where "_meta/op" != 'd'
)

select *
from final
