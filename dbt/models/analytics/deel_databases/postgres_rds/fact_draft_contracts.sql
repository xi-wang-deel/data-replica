{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}
--todo: migrate to a staging file
select
    draft_contract_id,
    contract_id,
    organization_id,
    --todo: fix integration type, prod changed to lowercase
    case
        when integration_type = 'BAMBOOHRGP' then 'Bamboo'
        when integration_type = 'GREENHOUSE' then 'GreenHouse'
        when integration_type = 'ASHBYHQ' then 'Ashby'
        when integration_type = 'HIBOB' then 'Hibob'
    end as integration_type,
    draft_name::text as draft_name,
    contract_type::text as contract_type,
    created_at,
    updated_at,
    deleted_at
from
    {{ active_snapshot('draft_contracts_snapshot') }}
