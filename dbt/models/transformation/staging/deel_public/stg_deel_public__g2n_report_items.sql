-- stg_deel_public__g2n_report_items.sql

{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        id::string as g2n_report_item_id,
        g2n_report_id,
        contract_id,


        -- Strings
        data['Base Salary']::string as base_salary,
        data['Net Salary']::string as net_salary,
        data['Contract id']::string as contract_oid,
        data['Employee Name']::string as employee_name,
        data['Employer Contribution']::string as employer_contribution,
        data['Employer Cost']::string as employer_cost,
        data['Gross Pay']::string as gross_pay,
        data['Net Pay']::string as net_pay,
        data['Paid Through Deel']::string as paid_through_deel,
        data['Not paid through Deel']::string as not_paid_through_deel,
        data['Total Severance Pay']::string as total_severance_pay,
        data['EOR-Ops Current Pay Cycle Base Salary']::string as eor_ops_current_paycycle_base_salary,
        data['EOR-Ops Severance Payout']::string as eor_ops_severance_payout,
        data['EOR-Ops Net Salary']::string as eor_ops_net_salary,
        data['EOR-Ops Vacation Accrual Payout']::string as eor_ops_vacation_accrual_payout,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        deleted_at,

        -- Semi-structured data
        data

    from {{ source('deel_public', 'g2n_report_items') }}
    where _fivetran_deleted = false
)

select *
from final

