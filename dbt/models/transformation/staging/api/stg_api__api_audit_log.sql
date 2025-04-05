-- stg_api__api_audit_log

{{
  config(
    materialized = 'view',
    schema = 'api',
    tags = ['daily']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        {{ dbt_utils.generate_surrogate_key(['dag_id', 'task_id', 'url', 'created_at', 'parameters', 'request_started_at']) }} as unique_key,
        dag_id,
        task_id,

        -- Strings
        url,
        payload,
        parameters,
        request_method,
        error_message,
        operator,

        -- Numerics
        status_code,
        rows_retrieved,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        request_started_at,
        request_ended_at

        -- Semi-structured data

        -- Other

    from {{ source('api', 'api_audit_log') }}
)

select *
from final
