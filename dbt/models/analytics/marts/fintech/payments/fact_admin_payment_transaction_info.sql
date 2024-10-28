-- fact_admin_payment_transaction_info.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['admin', 'hourly', 'transform']
) }}

with final as (
    select
        -- IDs
        payments_transaction_id,
        organization_id,
        withdrawal_id,

        -- Strings
        payment_type,
        review_status,
        allocation_status,
        org_id_source,

        -- Numerics
        allocated_amount
        -- Booleans

        -- Dates

        -- Timestamps

        -- Semi-structured data
    from
        {{ ref('stg_deel_admin__payments_transaction_info') }}
)

select *
from final
