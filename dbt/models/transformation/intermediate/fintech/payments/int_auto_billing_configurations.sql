-- int_auto_billing_configurations.sql

{{
  config(
    materialized = 'table',
    unique_key = 'payment_id',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        ab.auto_billing_configuration_id,
        ab.public_id,
        ab.organization_id,
        iff(array_size(ab.include_legal_entities) = 1, array_to_string(ab.include_legal_entities, ''), null)::number as recipient_legal_entity_id,
        ab.payment_method_id,
        ab.include_group_id,
        ab.sender_legal_entity_id,
        ab.profile_id,
        ab.attach_payment_statement_to_email_consented_by_profile_id,

        -- Strings
        ab.notification_type,
        ab.local_collection_country,
        ab.include_group_type,

        ab.emails,
        ab.include_contract_types,
        ab.include_currencies,
        ab.include_invoice_types,

        ab.billing_schedule_frequency,
        ab.billing_schedule_type,

        ab.attachment_payment_statement_type,
        ab.product_types,
        pm.payment_method,
        pm.payment_method_type,

        -- Numerics
        ab.billing_schedule_day_of_month,
        ab.billing_schedule_day_of_week,
        ab.include_legal_entities,

        -- Booleans
        ab.is_pay_group,
        ab.attach_invoice_to_email,
        ab.should_initiate_payment,
        ab.include_fees,
        ab.use_client_balance,
        -- Dates

        -- Timestamps
        ab.created_at,
        ab.updated_at,
        ab.deleted_at,
        ab.attach_payment_statement_to_email_consented_at,
        ab.disabled_at,

        -- Semi-structured data
        ab.custom_payment_instructions
    from {{ ref('stg_deel_public__auto_billing_configurations') }} as ab
        left join {{ ref('stg_deel_public__payment_methods') }} as pm
            on ab.payment_method_id = pm.method_id
)

select *
from final
