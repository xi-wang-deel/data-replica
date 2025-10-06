-- cih_organizations_countries

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'client_intelligence_hub',
    tags = ['client_intelligence_hub']
) }}

with final as (
    select *
    from {{ ref('int_account_country_enriched') }}
)

select *
from final

