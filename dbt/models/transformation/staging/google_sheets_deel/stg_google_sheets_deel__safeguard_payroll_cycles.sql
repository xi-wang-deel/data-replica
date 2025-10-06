-- stg_google_sheets_deel__safeguard_payroll_cycles.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['legal_entity_id', 'contract_id', 'payroll_cycle_id']) }} as unique_key,
        legal_entity_id,
        payroll_cycle_id,
        organization_id,
        contract_id,

        -- Strings
        legal_entity_name,
        legal_entity_country_code,
        organization_name,
        payroll_cycle_status,
        prm_name_prm_list,

        -- fix in string values aligned with stakeholder; should have only one "Payroll 360" value
        case
            when payroll_model = 'Payroll 360 (Workday Connect)' then 'Payroll 360'
            else payroll_model
        end as payroll_product,

        payroll_submodel as payroll_subproduct,

        -- standardization of payroll type following the names in Deel payroll models
        case
            when payroll_type = 'Main-Run' then 'REGULAR'
            when payroll_type = 'Off-Cycle' then 'OFFCYCLE'
        end as payroll_type,


        -- Numerics
        replace(of_estimated_payslips, ',', '')::number as estimated_payslips,
        replace(of_estimated_employees, ',', '')::number as estimated_employees,

        -- Booleans
        iff(trim(backfilled) = 'Yes', true, false) as is_record_backfilled,

        -- Dates
        date(payroll_cycle_start_date) as payroll_cycle_start_date,
        date(payroll_cycle_end_date) as payroll_cycle_end_date,
        date(contract_start_date) as contract_start_date,
        date(contract_end_date) as contract_end_date,
        reporting_month::date as reporting_month

        -- Timestamps
        -- Semi-structured data

    from {{ source('google_sheets_inhouse_ingestion', 'safeguard_payroll_cycles') }}
)

select * from final
