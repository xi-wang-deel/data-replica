-- fact_eor_off_cycles.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with final as (
    select
        eor_off_cycle_id,
        contract_id,
        invoice_id,
        type,
        invoice_type,
        due,
        created_at,
        updated_at
    from
        {{ ref('stg_deel_public__off_cycles') }}
)

select *
from final
