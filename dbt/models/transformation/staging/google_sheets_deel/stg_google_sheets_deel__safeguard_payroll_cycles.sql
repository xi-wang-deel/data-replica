-- stg_google_sheets_deel__safeguard_payroll_cycles.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['hourly']
  )
}}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['legal_entity_id', 'contract_id', 'payroll_cycle_id']) }} as unique_key,
        legal_entity_id,
        legal_entity_name,
        legal_entity_country_code,
        organization_id,
        organization_name,
        payroll_cycle_id,
        payroll_cycle_status,
        payroll_cycle_start_date,
        payroll_cycle_end_date,
        contract_id,
        contract_start_date,
        contract_end_date,
        prm_name_prm_list,
        reporting_month::date as reporting_month,
        _of_estimated_payslips as estimated_payslips,
        _of_estimated_employees as estimated_employees,
    from {{ source('google_sheets', 'safeguard_payroll_cycles') }}
)

select * from final
