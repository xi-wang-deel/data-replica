-- scorecard_retention_organization_monthly.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'sales_scorecard',
    tags = ['salesforce']
) }}

with final as (
    select *
    from {{ ref('int_retention_organization_monthly') }}
)

select *
from final

