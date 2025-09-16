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
        profile_id::integer as profile_id,
        attach_payment_statement_to_email_consented_by_profile_id::integer as attach_payment_statement_to_email_consented_by_profile_id,

        -- Strings
        notification_type::string as notification_type,
        local_collection_country::varchar(4) as local_collection_country,
        include_group_type::string as include_group_type,

        emails::array as emails,
        {{ fivetran_estuary_variant_mapping('include_contract_types') }}::array as include_contract_types,
        include_currencies::array as include_currencies,
        include_invoice_types::array as include_invoice_types,

        billing_schedule['frequency']::string as billing_schedule_frequency,
        billing_schedule['type']::string as billing_schedule_type,
        attachment_payment_statement_type::string as attachment_payment_statement_type,
        {{ fivetran_estuary_variant_mapping('product_types') }}::array as product_types,


        -- Numerics
        billing_schedule['dayOfMonth']::integer as billing_schedule_day_of_month,
        billing_schedule['dayOfWeek']::integer as billing_schedule_day_of_week,
        include_legal_entities::array as include_legal_entities,

        -- Booleans
        is_pay_group::boolean as is_pay_group,
        attach_invoice_to_email::boolean as attach_invoice_to_email,
        should_initiate_payment::boolean as should_initiate_payment,
        include_fees::boolean as include_fees,
        use_client_balance::boolean as use_client_balance,
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        created_at::timestamp_ntz as created_at,
        updated_at::timestamp_ntz as updated_at,
        deleted_at::timestamp_ntz as deleted_at,
        attach_payment_statement_to_email_consented_at::timestamp_ntz as attach_payment_statement_to_email_consented_at,
        disabled_at::timestamp_ntz as disabled_at,
        flow_published_at::timestamp_ntz as _fivetran_synced,

        -- Semi-structured data
        parse_json(billing_schedule) as billing_schedule,
        parse_json(custom_payment_instructions) as custom_payment_instructions
    from {{ source('deel_public_stream', 'auto_billing_configurations') }}
    where
        true
        and "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
