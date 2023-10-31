-- golden_deel_history.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'product',
    tags = ['weekly', 'product'],
    persist_docs = {'relation': true, 'columns': true}
) }}


with final as (
    select *
    from {{ ref('int_golden_deel_history') }}
)

select *
from final
