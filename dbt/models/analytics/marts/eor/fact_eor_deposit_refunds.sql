-- fact_eor_deposit_refunds.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with final as (
    select
        deposit_refund_id,
        eor_contract_id,
        refund_invoice_id,
        client_method_id,
        amount,
        total,
        is_refunded_off_platform,
        confirmed_at,
        created_at,
        updated_at
    from
        {{ ref('stg_deel_public__eor_deposit_refunds') }}
)

select *
from final
