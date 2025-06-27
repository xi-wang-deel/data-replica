-- fact_sync_contracts.sql

{{ config(
    materialized = 'table',
    unique_key = 'sync_entity_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        se.sync_entity_id,
        se.contract_oid,
        se.sync_run_id,
        sr.legal_entity_id,

        -- Strings
        sr.trigger_type,
        se.status as sync_entity_status,
        sr.status as sync_run_status,

        -- Numerics

        -- Booleans
        sr.is_full_sync,

        -- Dates

        -- Timestamps
        se.created_at as sync_entity_created_at,
        se.updated_at as sync_entity_updated_at

    from {{ ref('stg_deel_payroll_data_sync_hub__sync_entities') }} as se
        inner join {{ ref('stg_deel_payroll_data_sync_hub__sync_runs') }} as sr
            on se.sync_run_id = sr.sync_run_id
)

select *
from final
