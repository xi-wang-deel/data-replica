-- auto_billing_configurations.sql

{{
  config(
    materialized = 'table',
    unique_key = 'payment_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        auto_billing_configuration_id,
        public_id,
        organization_id,
        payment_method_id,
        include_group_id,
        sender_legal_entity_id,

        -- Strings
        notification_type,
        local_collection_country,
        include_group_type,

        emails,
        include_contract_types,
        include_currencies,

        billing_schedule_frequency,
        billing_schedule_type,

        -- Numerics
        billing_schedule_day_of_month,
        billing_schedule_day_of_week,
        include_legal_entities,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        deleted_at

        -- Semi-structured data
    from {{ ref('stg_deel_public__auto_billing_configurations') }}
)

select *
from final
