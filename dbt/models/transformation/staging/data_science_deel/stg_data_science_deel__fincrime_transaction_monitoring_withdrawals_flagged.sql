-- stg_data_science_deel__fincrime_transaction_monitoring_withdrawals_flagged.sql

{{ config(
    materialized = 'view',
    schema = 'data_science_deel',
    tags = ['ds_daily']
) }}

with final as (
    select
        -- IDs
        withdrawal_id,

        -- Strings

        -- Numbers

        -- Booleans

        -- Timestamps
        saved_at,

        -- Semi-structured
        conditions_met

    from {{ source('data_science', 'fincrime_transaction_monitoring_withdrawals_flagged') }}
)

select *
from final
qualify row_number() over (partition by withdrawal_id order by saved_at desc) = 1
