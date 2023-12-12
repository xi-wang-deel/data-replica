-- deel_billing_credits.sql
-- Marts model used in looker to show deel billing credit stats. Billing credits are currently only issued by CSMs

{{
  config(
    materialized = 'table',
    unique_key = 'balance_transaction_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly'],
    persist_docs={"relation": true, "columns": true}
) }}

with final as (
    select
        -- IDs
        balance_transaction_id,
        actor_id,
        organization_id,

        -- Strings
        organization_name,
        csm,
        actor_email,
        granted_reason,

        -- Numerics
        credit_amount,

        -- Dates
        created_month,
        created_date

    from {{ ref('int_deel_billing_credits_in') }}
)

select *
from final
