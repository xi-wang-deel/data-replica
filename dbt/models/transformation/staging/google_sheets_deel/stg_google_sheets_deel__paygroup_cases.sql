-- stg_google_sheets_deel__paygroup_cases.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        serial_number as case_number,

        -- Strings
        client_legal_name,
        client_group_name,
        country,
        implementation_manager as implementation_manager_email,
        project_phase as implementation_phase,
        actual_project_phase as actual_implementation_phase,
        frequency as paying_frequency,
        client_billing_currency,
        currency_ as currency,
        mrr_currency,
        module,
        contract_billing as contract_billing_type,
        current_implementation_status as implementation_status,

        -- Numbers
        min_processing_fee_sgd as min_processing_fee_in_local_currency,
        estimated_mrr_sgd as estimated_mrr_in_local_currency,
        estimated_implementation_setup_fee_sgd as estimated_implementation_setup_fee_in_local_currency,
        estimated_hc_mrr as estimated_hc_mrr_in_local_currency,
        pepm_charge_sgd as charge_per_employee_per_month_in_local_currency,
        headcount_per_month,
        headcount_from_sales,

        -- Booleans

        -- Dates
        try_to_date(estimated_live_date_implementation) as estimated_live_date_implementation,
        try_to_date(estimated_live_date_sales) as estimated_live_date_sales,
        try_to_date(actual_go_live_date) as actual_go_live_date,
        try_to_date(contract_date_sgtime) as contract_date,

        -- Timestamps
        _fivetran_synced as fivetran_synced_at

    from {{ source('google_sheets', 'paygroup_cases_input') }}
)

select *
from final
