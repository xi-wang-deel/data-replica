-- fact_draft_contracts.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform'],
    enabled = false
) }}

with final as (
    select
        draft_contract_id,
        contract_id,
        organization_id,
        integration_type,
        draft_name,
        contract_type,
        created_at,
        updated_at,
        deleted_at
    from
        {{ ref('stg_deel_public__draft_contracts') }}
)

select *
from final
