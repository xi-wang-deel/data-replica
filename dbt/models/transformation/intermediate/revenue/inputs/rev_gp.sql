-- rev_gp.sql

{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['hourly', 'revenue']
) }}
--rev stream id 45 onboarding/offboarding
{% set gp_onboarding_offboarding = ('gp_payroll_onboarding_fee', 'gp_payroll_offboarding_fee')
    %}
--rev stream id 54 new reports
{% set gp_new_reports = (
    'gp_offcycle_modifications_or_rerun_fee', 'gp_global_rerun_of_payroll_reports',
    'gp_new_reports_and_modifications')
    %}
--rev stream id 78 addons
{% set gp_add_ons = ('gp_add_on_fee', 'gp_meal_vouchers',
    'gp_work_visas', 'gp_advance_payments','gp_electronic_safe_payslips',
    'gp_bank_accounts_opened', 'gp_china_declarations',
    'gp_non_automated_lodgements', 'gp_employee_agreements',
    'gp_new_branch_creation_assistances', 'gp_exceptional_matters_hours',
    'gp_legal_control_assistance_hours', 'gp_medical_visits')
    %}

{% set gp_others = (
    'gp_payroll_entity_setup_fee', 'gp_payroll_funding_fee', 'gp_payroll_employee_service_fee', 'gp_payroll_software_fee', 'gp_payroll_fee_per_country')
    %}

{% set all_gp_types = (
    'gp_payroll_entity_setup_fee', 'gp_payroll_funding_fee', 'gp_offcycle_modifications_or_rerun_fee', 'gp_global_rerun_of_payroll_reports',
    'gp_new_reports_and_modifications', 'gp_payroll_onboarding_fee', 'gp_payroll_offboarding_fee', 'gp_payroll_connect_fee',
    'gp_add_on_fee', 'gp_meal_vouchers',
    'gp_work_visas', 'gp_advance_payments','gp_electronic_safe_payslips',
    'gp_bank_accounts_opened', 'gp_china_declarations',
    'gp_non_automated_lodgements', 'gp_employee_agreements',
    'gp_new_branch_creation_assistances', 'gp_exceptional_matters_hours',
    'gp_legal_control_assistance_hours', 'gp_medical_visits', 'gp_payroll_employee_fee', 'gp_payroll_entity_setup_fee', 'gp_yearly_closing_fee',
    'gp_parallel_run_fee', 'gp_payroll_employee_service_fee', 'gp_payroll_software_fee', 'gp_payroll_fee_per_country', 'bank_file_fee', 'gl_custom_configuration')
    %}


-- 36 (Platform fee) + 45
with conversion as (
    select
        conversion_date,
        from_currency,
        to_currency,
        fx_rate as fx_rate_from_forex
    from {{ ref('int_forex') }}
),

--bring the needed hourly reports for revenue reporting
reports as (
    select
        hr.hourly_report_id::number(38, 0) as report_id,
        hr.invoice_id,
        hr.currency as invoice_item_currency,
        hr.contract_id::number(38, 0) as invoice_item_contract,
        hr.type as invoice_item_type,
        hr.description as invoice_item_description,
        case
            --rev stream id 45 onboarding/offboarding
            when hr.type in {{ gp_onboarding_offboarding }} then 'gp_onboarding_offboarding_fee'
            -- rev stream id 54 new reports fee
            when hr.type in {{ gp_new_reports }} then 'gp_new_reports_fee'
            -- rev stream id 78 add ons fee
            when hr.type in {{ gp_add_ons }} then 'gp_add_ons'
            else hr.type
        end as gp_fee_type,
        hr.total as gp_fee

    from {{ ref('stg_deel_public__hourly_report') }} as hr
    where
        hr.type in {{ all_gp_types }}

    union all

    select
        servicereports_id::number(38, 0) as report_id,
        invoice_id,
        null as invoice_item_currency,
        contract_id::number(38, 0) as invoice_item_contract,
        type as invoice_item_type,
        description as invoice_item_description,
        type as gp_fee_type,
        amount as gp_fee

    from {{ ref('stg_deel_public__service_reports') }}
    where
        --those are the only types for GP flowing in service reports
        type in ('bank_file_fee', 'gl_custom_configuration')
),

--bring the cycle start date that will be the recognition date of revenue
gp_invoice_inputs as (
    select
        invoice_id,
        min(cycle_start_date) as inv_cycle_start_date,
        max(cycle_end_date) as inv_cycle_end_date
    from {{ ref('stg_deel_public__gp_invoice_inputs') }}
    group by 1
),

--join together invoices and hourly reports
gp_invoices as (
    select
        hr.report_id,
        inv.invoice_id,
        inv.invoice_oid,
        inv.contract_id,
        inv.currency as invoice_currency,
        inv.transaction_id,
        inv.currency as contract_currency,
        inv.profile_id,
        inv.team_id,
        inv.organization_id,
        inv.currency_rates,
        gpi.inv_cycle_start_date,
        gpi.inv_cycle_end_date,
        coalesce(gpi.inv_cycle_end_date, inv.issued_at)::date as revenue_date,
        inv.paid_at,
        inv.issued_at,
        inv.status,
        inv.conversion_rate as fx_rate_from_invoice,
        hr.invoice_item_currency,
        hr.invoice_item_contract,
        hr.invoice_item_type,
        hr.invoice_item_description,
        hr.gp_fee_type,
        hr.gp_fee
    from
        {{ ref('int_child_invoices') }} as inv
        inner join reports as hr
            on inv.invoice_id = hr.invoice_id
        left join gp_invoice_inputs as gpi
            on inv.invoice_oid = gpi.invoice_id
    where
        inv.status in ('pending', 'preprocessing', 'processing', 'paid')
        --it's possible to have gp revenues with the correct hourly reports but issued under
        --USP or PEO invoice types once those products share the entities for GP.
        and lower(inv.type) in ('global_payroll_fees', 'us_payroll_fee', 'peo', 'gp_fee')
        --revenue gp automated starts with invoices issued December 2023. Previously the source was manually revenue streams coming from finance
        and inv.issued_at >= '2023-12-01'
),

final as (
    select
        si.report_id,
        si.transaction_id,
        si.invoice_id,
        si.invoice_oid,
        si.contract_id,
        case
            when si.gp_fee_type = 'gp_payroll_employee_fee' then 36
            when si.gp_fee_type = 'gp_onboarding_offboarding_fee' then 45
            when si.gp_fee_type = 'gp_payroll_funding_fee' then 46
            when si.gp_fee_type = 'gp_payroll_entity_setup_fee' then 51
            when si.gp_fee_type = 'gp_new_reports_fee' then 54
            when si.gp_fee_type = 'gp_add_ons' then 78
            when si.gp_fee_type = 'gp_yearly_closing_fee' then 79
            when si.gp_fee_type = 'gp_parallel_run_fee' then 80
            when si.gp_fee_type = 'gp_payroll_employee_service_fee' then 137
            when si.gp_fee_type = 'gp_payroll_software_fee' then 138
            when si.gp_fee_type = 'gp_payroll_fee_per_country' then 145
            when si.gp_fee_type = 'bank_file_fee' then 170
            when si.gp_fee_type = 'gl_custom_configuration' then 171
            when si.gp_fee_type = 'gp_payroll_connect_fee' then 182
        end as revenue_stream_id,
        si.paid_at,
        si.issued_at,
        si.inv_cycle_start_date,
        si.inv_cycle_end_date,
        si.revenue_date,
        si.status,
        si.invoice_currency,
        si.contract_currency,
        si.profile_id,
        si.team_id,
        si.organization_id,
        si.invoice_item_currency,
        si.invoice_item_contract,
        si.invoice_item_type,
        si.gp_fee_type,
        si.invoice_item_description,
        fxt.fx_rate_from_forex,
        coalesce(si.fx_rate_from_invoice, fxt.fx_rate_from_forex) as c_fx_rate,
        si.gp_fee,
        round(si.gp_fee / c_fx_rate, 2) as gp_fee_usd
    from
        gp_invoices as si
        left join conversion as fxt
            on
                si.invoice_item_currency = fxt.to_currency
                and si.revenue_date = fxt.conversion_date
)

select *
from final
