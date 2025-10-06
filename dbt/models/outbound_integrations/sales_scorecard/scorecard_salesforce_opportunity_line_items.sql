-- scorecard_salesforce_opportunity_line_items.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'sales_scorecard',
    tags = ['salesforce']
) }}

with final as (
    select *
    from {{ ref('int_salesforce_opportunity_line_items') }}
)

select *
from final

