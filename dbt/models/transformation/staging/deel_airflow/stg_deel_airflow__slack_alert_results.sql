-- stg_deel_airflow__slack_alert_results

{{
  config(
    materialized = 'table',
    schema = 'deel_airflow',
    tags = ['alviere-alerts']
  )
}}

with final as (
    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['dag_id', 'run_id']) }} as unique_key,

        -- IDs
        run_id,

        -- Strings
        dag_id as dag_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,

        -- Semi-structured data
        query_results

        -- Other

    from {{ source('airflow', 'slack_alert_results') }}
    -- the unique key could be duped if the task in airflow is cleared, it would log the same query result
    -- so we prevent dupes using this qualify statement
    qualify row_number() over (partition by unique_key order by created_at desc) = 1
)

select *
from final
