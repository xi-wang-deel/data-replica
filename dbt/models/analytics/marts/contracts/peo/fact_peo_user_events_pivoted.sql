-- fact_peo_user_events_pivoted.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_peo',
    tags = ['hourly'],
  )
}}

with

final as (

    select
        unique_key,
        deel_profile_id,
        deel_contract_id,
        resource_id,
        prism_resource_request_id,
        position_requested_timestamp,
        position_approved_timestamp,
        work_location_requested_timestamp,
        work_location_approved_timestamp,
        ru_started_timestamp,
        ru_submitted_timestamp,
        ghq_started_timestamp,
        ghq_submitted_timestamp,
        services_selected_timestamp,
        entity_created_timestamp
    from {{ ref('int_peo_user_events_pivoted') }}

)

select *
from final
