-- deel_hr_hris_change_requests.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['deel_hr', 'daily']
    )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['change_requests.change_request_id', 'change_request_objects.change_request_object_id']) }}
            as unique_key,
        change_requests.*,
        change_request_objects.change_request_object_id,
        change_request_objects.public_id_column_type,
        change_request_objects.change_request_object_reason,
        change_request_objects.change_request_object_type,
        change_request_objects.change_request_object_operation,
        change_request_objects.change_request_object_table_name,
        change_request_objects.change_request_object_schema,
        change_request_objects.public_id_column_name,
        change_request_objects.change_request_object_status,
        change_request_objects.json_value
    from {{ ref('stg_deel_dos__change_requests') }} as change_requests
        inner join {{ ref('stg_deel_dos__change_request_objects') }} as change_request_objects
            on change_requests.change_request_id = change_request_objects.change_request_id
)

select * from final
