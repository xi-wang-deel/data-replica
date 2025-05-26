-- alert_new_source_columns.sql 


{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'slack_alerts',
    tags = ['slack_alerts']
) }}

with base as (
    select
        source,
        column_list,
        dbt_valid_from,
        row_number() over (partition by source order by dbt_updated_at desc) as rn
    from {{ ref('source_columns_snapshot') }}
)

select
    previous.source,
    array_except(actual.column_list, previous.column_list) as new_columns

from base as previous
    inner join base as actual
        on previous.source = actual.source
where
    previous.rn = 2 and actual.rn = 1 -- only compares the last 2 entries, as both the alert and the snapshots are daily
    and new_columns is not null
    and datediff(day, actual.dbt_valid_from, current_date) <= 1 -- prevents old entries from being sent every day
