-- auto_billing_configurations.sql

{{
  config(
    materialized = 'view',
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
        recipient_legal_entity_id,
        payment_method_id,
        include_group_id,
        sender_legal_entity_id,
        profile_id,
        attach_payment_statement_to_email_consented_by_profile_id,

        -- Strings
        notification_type,
        local_collection_country,
        include_group_type,

        emails,
        include_contract_types,
        include_currencies,
        include_invoice_types,

        billing_schedule_frequency,
        billing_schedule_type,

        attachment_payment_statement_type,
        product_types,
        payment_method,
        payment_method_type,

        -- Numerics
        billing_schedule_day_of_month,
        billing_schedule_day_of_week,
        include_legal_entities,

        -- Booleans
        is_pay_group,
        attach_invoice_to_email,
        should_initiate_payment,
        include_fees,
        use_client_balance,
        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        deleted_at,
        attach_payment_statement_to_email_consented_at,
        disabled_at,

        -- Semi-structured data
        custom_payment_instructions
    from {{ ref('int_auto_billing_configurations') }}
)

select *
from final
