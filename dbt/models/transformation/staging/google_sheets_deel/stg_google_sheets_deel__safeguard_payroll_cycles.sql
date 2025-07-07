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
        date(payroll_cycle_start_date) as payroll_cycle_start_date,
        date(payroll_cycle_end_date) as payroll_cycle_end_date,
        contract_id,
        date(contract_start_date) as contract_start_date,
        date(contract_end_date) as contract_end_date,
        prm_name_prm_list,
        reporting_month::date as reporting_month,
        replace(of_estimated_payslips, ',', '')::number as estimated_payslips,
        replace(of_estimated_employees, ',', '')::number as estimated_employees
    from {{ source('google_sheets_inhouse_ingestion', 'safeguard_payroll_cycles') }}
)

select * from final
