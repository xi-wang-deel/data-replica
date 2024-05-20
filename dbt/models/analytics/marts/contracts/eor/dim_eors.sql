-- dim_eors.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}


with final as (
    select
        -- Primary key
        eor_id,

        -- IDs
        eor_profile_id,
        team_id,
        eor_taxdata_id,
        last_health_provider_id,
        icp_id,
        legal_entity_id,
        billing_legal_entity_id,
        legal_entity_vat_id,

        -- Strings
        country,
        eor_type,
        health_insurance_status,
        quote_currency,
        payroll_cycle_type,
        pay_day_type,
        signatory_position,
        sample_ea_file_name,
        eor_internal_name,
        eor_name,
        eor_email,
        eor_legal_name,
        eor_state,
        eor_city,
        eor_address,
        eor_zip,
        signer_name_on_sow_and_ea,
        icp_name,
        legal_entity_phone_number,
        legal_entity_registration_number,
        billing_legal_entity_name,
        core_ops_country_owner_name,
        core_ops_country_owner_email,

        -- Numerics
        original_eor_management_commission,
        payment_due_day,
        first_payroll_lock,
        second_payroll_lock,
        first_payroll_end,
        pay_day,

        -- Booleans
        is_deel,
        is_affiliate,
        is_enabled,
        has_health_insurance,
        has_work_visa,
        is_deposit_accrual_enabled,
        is_internal,
        is_invoice_breakdown_enabled,
        is_countersign_enabled,
        is_auto_quote_validation_enabled,
        is_employee_agreement_countersign_enabled,

        -- Timestamps
        auto_quote_validation_enabled_at

    from
        {{ ref('int_eors') }}
)

select *
from final
