-- column_classification.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_CUSTOMER_ANALYTICS_REPORTING_DB'),
    schema = 'ddd_admin',
    tags = ['ddd', 'ddd_source'],
    )
}}

with final as (
    select
        table_name,
        column_name,
        is_pii,
        is_compensation_information
    from {{ ref('seed__column_classification') }}
)

select *
from final
