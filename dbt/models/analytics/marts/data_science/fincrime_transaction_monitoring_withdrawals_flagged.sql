-- fincrime_transaction_monitoring_withdrawals_flagged.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_science',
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

    from {{ ref('stg_data_science_deel__fincrime_transaction_monitoring_withdrawals_flagged') }}
)

select *
from final
