-- stg_airflow_deel__dbt_log_parser.sql

{{
  config(
    materialized = 'view',
    schema = 'airflow_deel',
    tags = ['airflow']
  )
}}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['run_id', 'path', 'start_date']) }} as error_key,
        {{ dbt_utils.generate_surrogate_key(['run_id', 'dag_id']) }} as run_key,
        invocation_id,
        dag_id,
        task_id,
        run_id,
        slack_id,
        trim(replace(clean_node_name, '\n', '')) as node_id,

        -- Strings
        model_owner as error_owner,
        process_type as error_type,
        depends_on,
        status as error_status,
        trim(replace(message, '\n', '')) as error_message,
        trim(replace(path, '\n', '')) as error_path,

        -- Numbers
        result::int as error_result,
        duration,
        models_skipped as nodes_skipped,

        -- Booleans
        process_type in ('model', 'snapshot') and status = 'error' as is_model_error,
        process_type = 'test' and status = 'error' as is_test_error,
        process_type = 'test' and status = 'warn' as is_test_warning,
        process_type = 'test' and status = 'fail' as is_test_failure,

        -- Dates
        start_date,
        end_date

    from {{ source('airflow', 'dbt_log_parser') }}
)

select *
from final
