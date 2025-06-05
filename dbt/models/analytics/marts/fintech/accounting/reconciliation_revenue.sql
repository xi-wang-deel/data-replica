-- reconciliation_revenue

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    tags = ['daily']
) }}

with final as (
     {{ dbt_utils.union_relations([ref('int_netsuite_reconciliation_revenue'),ref('revenue_reconciliation_snapshot')]) }} --noqa
)

select
    {{ dbt_utils.generate_surrogate_key(['primary_key','_dbt_source_relation','dbt_valid_from']) }} as surrogate_key,
    iff(_dbt_source_relation like '%snapshot%', 'snapshot', 'live') as report_type,
    * exclude (_dbt_source_relation)
from final
where report_type = 'live'
