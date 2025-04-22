-- reconciliation_account_receivable

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'accounting',
    unique_key = 'unique_key',
    tags = ['hourly']
) }}

{% set list_months = generate_month_list_from_date() %} -- Returns list of dates formatted as - line[1]: 2024_01_01, line[2]: 2024-01-01

with final as (
     {{ dbt_utils.union_relations([ref('int_netsuite_reconciliation_account_receivable'),ref('reconciliation_account_receivable_snapshot')]) }} --noqa
)

select
    {{ dbt_utils.generate_surrogate_key(['unique_key','_dbt_source_relation','dbt_valid_from']) }} as surrogate_key,
    iff(_dbt_source_relation like '%snapshot%', 'snapshot', 'live') as report_type,
    * exclude (_dbt_source_relation, unique_key)
from final
where report_type = 'live'
