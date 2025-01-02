-- stg_data_science_deel__fincrime_transaction_monitoring_payments_flagged.sql

{{ config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['ds_daily']
) }}

with final as (
    select
        -- IDs
        invoice_id,

        -- Strings

        -- Numbers

        -- Booleans

        -- Timestamps
        saved_at::date as saved_at,

        -- Semi-structured
        conditions_met

    from {{ source('data_science', 'fincrime_transaction_monitoring_payments_flagged') }}
)

select *
from final
