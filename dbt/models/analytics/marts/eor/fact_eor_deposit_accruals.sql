-- fact_eor_deposit_accruals.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with final as (
    select
        deposit_accrual_id,
        eor_contract_id,
        total_months,
        months_left,
        status,
        total,
        created_at,
        updated_at
    from
        {{ ref('stg_deel_public_eor__deposit_accruals') }}
)

select *
from final
