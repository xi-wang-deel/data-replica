{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'syncari',
    tags = ['daily']
) }}

select
    {{ dbt_utils.star(ref('export_deel_snowflake__dim_organization_snapshot'),
        except=['dbt_scd_id', 'dbt_updated_at', 'dbt_valid_from', 'dbt_valid_to']) }},
    dbt_valid_from as updated_at
from {{ ref('export_deel_snowflake__dim_organization_snapshot') }}
where dbt_valid_to is null
