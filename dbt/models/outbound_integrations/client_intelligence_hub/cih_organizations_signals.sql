-- cih_organizations_signals

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'client_intelligence_hub',
    tags = ['client_intelligence_hub']
) }}

with final as (
    select *
    from {{ ref('int_client_intelligence_account_signals') }}
)

select *
from final

