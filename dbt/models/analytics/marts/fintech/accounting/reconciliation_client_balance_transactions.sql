-- reconciliation_client_balance_transactions

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    unique_key = 'unique_key',
    tags = ['hourly']
) }}

with final as (
     {{ dbt_utils.union_relations([ref('int_netsuite_reconciliation_client_balance_transactions'),ref('reconciliation_client_balance_transactions_snapshot')]) }} --noqa
)

select
    {{ dbt_utils.generate_surrogate_key(['unique_key','_dbt_source_relation','dbt_valid_from']) }} as surrogate_key,
    iff(_dbt_source_relation like '%snapshot%', 'snapshot', 'live') as report_type,
    * exclude (_dbt_source_relation, unique_key)
from final
