-- fact_api_ingestions.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}


with final as (
    select
        -- Primary Key

        -- IDs
        unique_key,
        dag_id,
        task_id,

        -- Strings
        url,
        split_part(url, '?', 1) as endpoint,
        payload,
        parameters,
        request_method,
        error_message,
        operator,

        -- Numerics
        status_code,
        rows_retrieved,
        datediff('second', request_started_at, request_ended_at) as request_duration,

        -- Booleans
        iff(status_code = 200, true, false) as success,

        -- Dates
        created_at::date as created_date,

        -- Timestamps
        created_at

        -- Semi-structured data

        -- Other

    from {{ ref('stg_api__api_audit_log') }}
)

select *
from final
