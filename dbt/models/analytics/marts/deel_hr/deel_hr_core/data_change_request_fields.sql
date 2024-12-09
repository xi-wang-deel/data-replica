-- data_change_request_fields

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['deel_hr', 'hourly']
    )
}}

with
final as (

    select
        data_change_approval_request_field_id,
        approval_request_id,
        data_change_request_field
    from {{ ref('int_deel_hr__data_change_request_fields') }}
)

select *

from final
