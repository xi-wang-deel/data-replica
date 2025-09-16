-- fact_payroll_processing.sql

{{ config(
    materialized = 'view',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        unique_key,

        /* employee / employment fields */
        contract_oid,
        contract_id,
        employment_payroll_event_id,
        employment_id,
        worker_profile_id,
        worker_user_id,

        /* payroll cycle fields */
        payroll_event_id,
        payroll_settings_id,

        /* client fields */
        payroll_legal_entity_id,
        -- only EOR should have payroll entity <> than client entity
        client_legal_entity_id,
        payroll_organization_id,
        client_organization_id,

        /* G2N fields */
        g2n_report_id,

        /* payout request fields */
        payout_request_id,
        payout_package_id,
        third_party_id,

        /* payslips fields */
        payslip_id,
        payroll_package_id,

        -- STRINGS
        /* employee / employment fields */
        contract_type_main,
        employee_status,

        /* payroll cycle fields */
        payroll_settings_name,
        payroll_cycle_reference,
        cycle_state,
        payroll_event_type,
        experience_type,
        cycle_action_state,
        payroll_last_step_state,
        payroll_payment_method,

        /* client and payroll entity fields */
        payroll_legal_entity_name,
        payroll_legal_entity_country_code,
        payroll_organization_name,
        client_legal_entity_name,
        client_legal_entity_country,
        client_organization_name,

        /* G2N fields */
        g2n_currency_code,
        g2n_validation_category,

        /* payout request fields */
        payout_request_currency_code,
        payout_request_status,
        payout_request_payment_timeliness,

        /* payslips fields */
        last_payslip_status,

        -- NUMERICS
        /* employee / employment fields */
        /* payroll cycle fields */
        payroll_current_version,

        /* client fields */
        /* G2N fields */
        base_salary,
        gross_pay,
        net_pay,
        paid_through_deel,
        not_paid_through_deel,
        employer_cost,
        funding_amount,

        /* payout request fields */
        payout_request_amount,

        /* payslips fields */

        -- BOOLEANS
        /* employee / employment fields */
        /* payroll cycle fields */
        is_soft_gp_enabled,
        has_embedded_payroll_enabled,
        is_cycle_missing_payroll_package,
        is_cycle_missing_payroll_step,
        is_contract_in_client_payroll_report,

        /* client fields */
        /* G2N fields */
        is_cycle_missing_g2n_report,
        has_cycle_g2n_blocking_errors,

        /* payout request fields */
        /* payslips fields */
        is_payslip_published_on_time,

        -- DATES
        /* employee / employment fields */
        /* payroll cycle fields */
        cycle_start_date,
        cycle_lock_at,
        cycle_end_date,

        /* client fields */
        /* G2N fields */
        /* payout request fields */
        payout_request_due_date,

        /* payslips fields */
        expected_payslips_published_date,

        -- TIMESTAMPS
        /* employee / employment fields */
        /* payroll cycle fields */
        payroll_event_created_at,

        /* client fields */
        /* G2N fields */
        /* payout request fields */
        last_request_created_at,
        last_request_approved_at,
        last_request_payment_done_at,

        /* payslips fields */
        last_payslip_created_at,
        last_payslip_published_at

    from {{ ref('int_payroll_processing') }}
)

select *
from final
