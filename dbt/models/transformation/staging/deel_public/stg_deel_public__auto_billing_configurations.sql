-- stg_deel_public__auto_billing_configurations.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id::integer as auto_billing_configuration_id,
        public_id::string as public_id,
        organization_id::integer as organization_id,
        payment_method_id::integer as payment_method_id,
        include_group_id::integer as include_group_id,
        sender_legal_entity_id::array as sender_legal_entity_id,

        -- Strings
        notification_type::string as notification_type,
        local_collection_country::varchar(4) as local_collection_country,
        include_group_type::string as include_group_type,

        emails::array as emails,
        include_contract_types::array as include_contract_types,
        include_currencies::array as include_currencies,

        billing_schedule['frequency']::string as billing_schedule_frequency,
        billing_schedule['type']::string as billing_schedule_type,

        -- Numerics
        billing_schedule['dayOfMonth']::integer as billing_schedule_day_of_month,
        billing_schedule['dayOfWeek']::integer as billing_schedule_day_of_week,
        include_legal_entities::array as include_legal_entities,

        -- Booleans

        -- Dates

        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        deleted_at::timestamp_ntz as deleted_at,
        _fivetran_synced::timestamp_ntz as _fivetran_synced,
        _fivetran_deleted::boolean as _fivetran_deleted,

        -- Semi-structured data
        billing_schedule
    from {{ source('deel_public', 'auto_billing_configurations') }}
    where true
        and _fivetran_deleted = false
        and deleted_at is null
)

select *
from final



