-- stg_snowflake_security_monitoring__query_history_archive.sql

{{
  config(
    materialized = 'incremental',
    schema = 'snowflake_security_monitoring',
    tags = ['daily'],
  )
}}

-- this cte just selects 'select' statements from three databases.
with import as (
    select
        query_id,
        user_name,
        start_time,
        query_text,
        database_name,
        query_type
    from {{ source('security_monitoring', 'query_history_archive') }}
    where
        -- Include DEV_ANALYTICS because a lot of Looker analytics occurs in that DB
        database_name in ('RAW', 'TRANSFORMATION', 'ANALYTICS', 'DEV_ANALYTICS')
        and query_type in ('SELECT', 'CREATE_TABLE_AS_SELECT', 'CREATE_VIEW')
        and user_name not in ('ML_USER', 'amplitude_user', 'FIVETRAN_USER', 'AIRFLOW_USER')
    {% if is_incremental() %} --noqa
            and start_time > (select max(start_time) from {{ this }})
    {% endif %}
),

final as (
    select
        query_id,
        user_name,
        start_time,
        query_text,
        object_construct(
            'query_id', query_id::variant,
            'user_name', user_name::variant,
            'start_time', start_time::variant,
            'query_text', query_text::variant
        ) as query_object
    from import
    group by 1, 2, 3, 4
)

select *
from final
