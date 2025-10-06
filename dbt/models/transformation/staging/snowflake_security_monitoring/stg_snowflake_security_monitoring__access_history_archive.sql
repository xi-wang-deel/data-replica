-- stg_snowflake_security_monitoring__access_history_archive.sql

{{
  config(
    materialized = 'incremental',
    transient = false,
    schema = 'snowflake_security_monitoring',
    tags = ['daily'],
    on_schema_change = 'append_new_columns'
  )
}}

with final as (
    select
        query_id,
        query_start_time,
        user_name,
        direct_objects_accessed,
        objects_modified
    from {{ source('security_monitoring', 'access_history_archive') }}
    where
        user_name not in ('ML_USER', 'amplitude_user', 'FIVETRAN_USER', 'AIRFLOW_USER')
    {% if is_incremental() %} --noqa
            and query_start_time > (select max(query_start_time) from {{ this }})
    {% endif %}
)

select *
from final
