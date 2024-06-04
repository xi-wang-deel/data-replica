-- prism_resource_requests.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_peo',
    tags = ['hourly'],
  )
}}

with final as (
    select
        -- IDs
        prism_resource_request_id,
        public_id,
        external_entity_id,
        contract_id,

        -- Strings
        description,
        status,
        resource,

        -- Timestamps
        created_at,
        updated_at

    from {{ ref('int_prism_resource_requests') }}
)

select *
from final
