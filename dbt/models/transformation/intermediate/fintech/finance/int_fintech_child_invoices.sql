-- int_fintech_child_invoices

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with int_child_invoices as (
    select *
    from {{ ref('int_child_invoices') }}
),

int_hourly_report as (
    select *
    from {{ ref('int_hourly_report') }}
),

fintech_child_invoices_shield as (
    select *
    from {{ ref('int_fintech_child_invoices_shield') }}
),

int_contractor_balances_cumulative as (
    select *
    from {{ ref('int_contractor_balances_cumulative') }}
    where
        transaction_type = 'pay_in' and contract_contractor_type = 'contractor'
),

revenues_base as (
    select *
    from {{ ref('fact_revenues_base') }}
),

int_finance_contracts as (
    select *
    from {{ ref('int_finance_contracts') }}
),

payment_statements as ( /* select only paid parent invoices. This will be inner joined in the final CTE to keep only child invoices with paid parents */
    select invoice_id
    from {{ ref('int_payment_statements') }}
    where
        status in ('paid', 'processing')
),

base_tms as ( /* select tms provider per invoice */
    select
        invoice_id,
        provider
    from {{ ref('int_reconciliation_invoices') }}
    /* filter only one provider per invoice.
     it's prioritizing the most recent INCOMING transaction */
    qualify
        row_number() over (
            partition by invoice_id
            order by direction asc, transaction_created_at desc
        ) = 1
),

service_reports as (
    select
        invoice_id,
        /* invoices that were uploaded manually in fact revenues, without the invoice_id */
        max(iff(type in ('global_hr_consulting_project_fee'), true, false)) as is_hr_consulting_fee,
        max(iff(type in ('global_hr_consulting_annual_subscription_fee'), true, false)) as is_annual_hr_consulting_fee,

        sum(iff(type in ('peo_payroll_cost'), amount, 0)) as peo_payroll_cost_lc
    from {{ ref('stg_deel_public__service_reports') }}
    where type in ('global_hr_consulting_project_fee', 'global_hr_consulting_annual_subscription_fee', 'peo_payroll_cost', 'peo_fee')
    group by all
),

most_recent_service_reports as ( /* select the most recent service report period for each invoice and convert period_id to a date */
    select
        to_date(period_id || '-01') as service_period_at,
        invoice_id
    from {{ ref('stg_deel_public__service_reports') }}
    qualify row_number() over (partition by invoice_id order by period_id desc) = 1
),

fact_invoice_line_item as (/* child invoice line item amount explanation */
    select
        li.invoice_id,
        sum(iff(li.type = 'OFFICE_SOLUTION_COST', li.total, 0)) as office_solution_amount_lc, --pass_through_expense
        sum(iff(li.type in ('MOBILITY_EXPENSE_GOVERNMENT_FEES', 'MOBILITY_USCIS_PREMIUM_PROCESSING', 'MOBILITY_EXPENSE_TRANSLATION'), li.total, 0)) as mobility_expense_amount_lc, --pass_through_expense
        sum(iff(li.type in ('US_PAYROLL_MAILING_FEE', 'US_PAYROLL_FRANCHISE_REGISTRATION_STATE_FILING_FEE', 'US_PAYROLL_REGISTERED_AGENT_ANNUAL_SUBSCRIPTION_FEE', 'US_PAYROLL_CERTIFICATE_OF_GOOD_STANDING_FEE'), li.total, 0)) as us_payroll_lc, --pass_through_expense
        sum(
            iff(
                (ci.type = 'LEGAL_EQUITY' and li.type = 'EQUITY_ANNUAL_SUBSCRIPTION_FEE')
                or (ci.type = 'LEGAL_CONSULTING' and li.type = 'GLOBAL_HR_CONSULTING_ANNUAL_SUBSCRIPTION_FEE')
                or (ci.type = 'EOR_MANAGEMENT_FEE' and li.type = 'EOR_TRAVEL_INSURANCE_ANNUAL_SUBSCRIPTION_FEE')
                or (ci.type = 'PAYMENT' and li.type = 'TRAVEL_INSURANCE_ANNUAL_SUBSCRIPTION_FEE'),
                li.total,
                0
            )
        ) as total_12m_deffered_revenue_lc,
        sum(
            iff(
                (ci.type = 'PAYMENT' and li.type = 'HOFY_EQUIPMENT_SEMIANNUAL_SUBSCRIPTION_FEE'),
                li.total,
                0
            )
        ) as total_6m_deffered_revenue_lc,
        sum(iff(li.type = 'EOR_TAX_VAT', li.total, 0)) as eor_vat_amount_lc,
        sum(iff(li.type = 'GP_VAT_TAX', li.total, 0)) as gp_vat_tax_lc,
        sum(iff(li.type = 'DEEL_IT_VAT', li.total, 0)) as deel_it_vat_lc,
        sum(iff(li.type in ('SHIELD_MANAGEMENT_FEE', 'EOR_ANYTIME_PAYROLL_FEE', 'EOR_MANAGEMENT_FEE', 'EOR_LOCAL_COLLECTION_FEE'), li.total, 0))
            as line_refunded_revenue_lc,
        sum(iff(li.type = 'LOCAL_TAX_REIMBURSEMENT_FEE', li.total, 0)) as local_tax_reimbursement_fee_lc,
        sum(
            case
                when
                    li.description like '%Fee%'
                    or li.description like '%FEES%'
                    or li.description like '%SETUP FEE%'
                    or li.description like '%ADMINISTRATIVE FEE%'
                    then 0
                when li.type = 'PEO_PAYROLL_COST' then li.total
                else 0
            end
        ) as peo_payroll_cost_lc,
        sum(
            iff(
                li.type in (
                    'DEEL_IT_IT_SEAT',
                    'DEEL_IT_MDM',
                    'DEEL_IT_SAAS',
                    'DEEL_IT_SERVICE_BUNDLE',
                    'DEEL_IT_RENTAL',
                    'DEEL_IT_EXTENDED_WARRANTY',
                    'DEEL_IT_IT_SERVICE_DESK'
                )
                and ci.status != 'refunded',
                coalesce(
                    greatest(datediff(month, current_date(), li.date_service_end) - 1, 0)
                    *
                    (li.total / nullif(datediff(month, li.date_service_start, li.date_service_end), 0)),
                    0
                ),
                0
            )
        ) as deel_it_deferred_revenue_lc
    from {{ ref('stg_deel_public__invoice_line_item') }} as li
        left join int_child_invoices as ci
            on li.invoice_id = ci.invoice_id
    group by all
),

base_revenue as (/* child invoice IC and EOR revenue */
    select
        invoice_id,
        sum(iff(revenue_stream_id = 76, revenue_in_local_currency, 0)) as late_payment_fee_lc,
        sum(iff(revenue_stream_id = 76, revenue_in_usd, 0)) as late_payment_fee_usd,
        sum(iff(revenue_stream_id = 112, revenue_in_local_currency, 0)) as netx_service_fee_lc,
        sum(iff(revenue_stream_id = 112, revenue_in_usd, 0)) as netx_service_fee_usd,

        sum(iff(revenue_stream_id = 28, revenue_in_local_currency, 0)) as contractor_saas_fees_revenue_lc,
        sum(iff(revenue_stream_id = 28, revenue_in_usd, 0)) as contractor_saas_fees_revenue_usd,
        sum(iff(revenue_stream_id = 29, revenue_in_local_currency, 0)) as contractor_service_fees_revenue_lc,
        sum(iff(revenue_stream_id = 29, revenue_in_usd, 0)) as contractor_service_fees_revenue_usd,
        sum(iff(revenue_stream_id in (134, 139), revenue_in_local_currency, 0)) as other_contractor_revenue_lc,
        sum(iff(revenue_stream_id in (134, 139), revenue_in_usd, 0)) as other_contractor_revenue_usd,

        sum(iff(revenue_stream_id = 9, revenue_in_local_currency, 0)) as eor_management_fee_lc,
        sum(iff(revenue_stream_id = 9, revenue_in_usd, 0)) as eor_management_fee_usd,
        sum(iff(revenue_stream_id in (10, 176, 177), revenue_in_local_currency, 0)) as eor_benefits_admin_lc,
        sum(iff(revenue_stream_id in (10, 176, 177), revenue_in_usd, 0)) as eor_benefits_admin_usd,
        sum(iff(revenue_stream_id = 41, revenue_in_local_currency, 0)) as eor_benefits_share_lc,
        sum(iff(revenue_stream_id = 41, revenue_in_usd, 0)) as eor_benefits_share_usd,
        sum(iff(revenue_stream_id in (147, 148), revenue_in_local_currency, 0)) as eor_benefit_premium_lc,
        sum(iff(revenue_stream_id in (147, 148), revenue_in_usd, 0)) as eor_benefit_premium_usd,
        sum(iff(revenue_stream_id = 57, revenue_in_local_currency, 0)) as eor_offboarding_fee_lc,
        sum(iff(revenue_stream_id = 57, revenue_in_usd, 0)) as eor_offboarding_fee_usd,
        sum(iff(revenue_stream_id = 183, revenue_in_local_currency, 0)) as eor_health_safety_training_fee_lc,
        sum(iff(revenue_stream_id = 183, revenue_in_usd, 0)) as eor_health_safety_training_fee_usd,
        sum(iff(revenue_category = 'EOR', revenue_in_local_currency, 0))
        - sum(iff(revenue_stream_id in (9, 41, 57, 183), revenue_in_local_currency, 0)) as other_eor_revenue_lc,
        sum(iff(revenue_category = 'EOR', revenue_in_usd, 0))
        - sum(iff(revenue_stream_id in (9, 41, 57, 183), revenue_in_usd, 0)) as other_eor_revenue_usd,

        sum(iff(revenue_stream_id = 38, revenue_in_local_currency, 0)) as eor_immigration_services_lc, /* revenue_category = 'EOR immigration fees'*/
        sum(iff(revenue_stream_id = 38, revenue_in_usd, 0)) as eor_immigration_services_usd,
        sum(iff(revenue_category = 'Global payroll', revenue_in_local_currency, 0)) as total_gp_revenue_lc,
        sum(iff(revenue_category = 'Global payroll', revenue_in_usd, 0)) as total_gp_revenue_usd,
        sum(iff(revenue_category = 'US Payroll', revenue_in_local_currency, 0)) as us_payroll_fee_lc,
        sum(iff(revenue_category = 'US Payroll', revenue_in_usd, 0)) as us_payroll_fee_usd,
        sum(iff(revenue_category = 'Mobility' and revenue_stream_id != 38, revenue_in_local_currency, 0)) as mobility_fee_lc,
        sum(iff(revenue_category = 'Mobility' and revenue_stream_id != 38, revenue_in_usd, 0)) as mobility_fee_usd,
        sum(iff(revenue_category = 'PEO Revenues', revenue_in_local_currency, 0)) as peo_fee_lc,
        sum(iff(revenue_category = 'PEO Revenues', revenue_in_usd, 0)) as peo_fee_usd,
        sum(iff(revenue_stream_id in (67, 71), revenue_in_local_currency, 0)) as travel_insurance_revenue_lc,
        sum(iff(revenue_stream_id in (67, 71), revenue_in_usd, 0)) as travel_insurance_revenue_usd,
        sum(iff(revenue_category = 'WeWork Access Fee', revenue_in_local_currency, 0)) as wework_access_fee_revenue_lc,
        sum(iff(revenue_category = 'WeWork Access Fee', revenue_in_usd, 0)) as wework_access_fee_revenue_usd,
        sum(iff(revenue_category = 'hofyEquipment', revenue_in_local_currency, 0)) as hofy_equipment_revenue_lc,
        sum(iff(revenue_category = 'hofyEquipment', revenue_in_usd, 0)) as hofy_equipment_revenue_usd,
        sum(iff(revenue_category = 'Deel IT', revenue_in_local_currency, 0)) as deel_it_revenue_lc,
        sum(iff(revenue_category = 'Deel IT', revenue_in_usd, 0)) as deel_it_revenue_usd,
        sum(iff(revenue_category = 'Premium', revenue_in_local_currency, 0)) as premium_revenue_lc, --saas subscription contractor
        sum(iff(revenue_category = 'Premium', revenue_in_usd, 0)) as premium_revenue_usd,
        sum(iff(revenue_category = 'Background Checks Fee', revenue_in_local_currency, 0)) as backgroup_checks_revenue_lc,
        sum(iff(revenue_category = 'Background Checks Fee', revenue_in_usd, 0)) as backgroup_checks_revenue_usd,
        sum(iff(revenue_stream_id in (75, 172), revenue_in_local_currency, 0)) as eor_termination_fee_lc,
        sum(iff(revenue_stream_id in (75, 172), revenue_in_usd, 0)) as eor_termination_fee_usd,
        sum(iff(revenue_category = 'Global HR Consulting', revenue_in_local_currency, 0)) as global_hr_consulting_fee_lc,
        sum(iff(revenue_category = 'Global HR Consulting', revenue_in_usd, 0)) as global_hr_consulting_fee_usd,
        sum(iff(revenue_category = 'Equity', revenue_in_local_currency, 0)) as equity_fee_lc,
        sum(iff(revenue_category = 'Equity', revenue_in_usd, 0)) as equity_fee_usd,
        sum(iff(revenue_category = 'Deel Engage', revenue_in_local_currency, 0)) as deel_engage_fee_lc,
        sum(iff(revenue_category = 'Deel Engage', revenue_in_usd, 0)) as deel_engage_fee_usd,
        sum(iff(revenue_category = 'Deel shield', revenue_in_local_currency, 0)) as deel_shield_fee_lc,
        sum(iff(revenue_category = 'Deel shield', revenue_in_usd, 0)) as deel_shield_fee_usd,
        sum(iff(revenue_category = 'Consulting Services', revenue_in_local_currency, 0)) as consulting_services_fee_lc,
        sum(iff(revenue_category = 'Consulting Services', revenue_in_usd, 0)) as consulting_services_fee_usd,
        sum(iff(revenue_category in ('Equipment', 'CustomDomain', 'DPA Agreement'), revenue_in_local_currency, 0))
            as custom_domain_dpa_equipment_fee_lc,
        sum(iff(revenue_category in ('Equipment', 'CustomDomain', 'DPA Agreement'), revenue_in_usd, 0)) as custom_domain_dpa_equipment_fee_usd,
        sum(iff(revenue_category in ('Other', 'WFP', 'ATS', 'DPO'), revenue_in_local_currency, 0))
        - sum(iff(revenue_stream_id = 172, revenue_in_local_currency, 0)) as other_revenue_lc,
        sum(iff(revenue_category in ('Other', 'WFP', 'ATS', 'DPO'), revenue_in_usd, 0))
        - sum(iff(revenue_stream_id = 172, revenue_in_usd, 0)) as other_revenue_usd,
        sum(revenue_in_local_currency) as total_revenue_lc,
        sum(revenue_in_usd) as total_revenue_usd

    from revenues_base
    where
        revenue_category in (
            'EOR', 'Contractor fees', 'Global payroll', 'EOR immigration fees', 'TravelInsurance',
            'WeWork Access Fee', 'hofyEquipment', 'Premium', 'Background Checks Fee', 'Fintech invoice',
            'Not SaaS EOR', 'Global HR Consulting', 'Equity', 'Deel Engage', 'Deel shield', 'Consulting Services',
            'US Payroll', 'Mobility', 'Equipment', 'CustomDomain', 'DPA Agreement', 'PEO Revenues', 'Other',
            'Benefits', 'Deel IT', 'WFP', 'ATS', 'DPO'
        )
        and invoice_id is not null
    group by all
),

eor_partner_management_fee_revenue as ( /* % of the eor management fee between deel and eor partner */
    select
        invoice_id,
        /* weighted avearge of the eor_management_commission per invoice
        a few cases when there's more than 1 management fee per invoice */
        div0(sum(eor_management_commission * management_fee), sum(management_fee)) as eor_management_commission
    from {{ ref('rev_eor_revenues') }}
    where
        (amount_usd > 0 or (amount_usd = 0 and mobility_revenue_usd = 0))
        and has_management_line_item = true
    group by all
),

base_hourly_report as ( /* invoice amount detail using invoice hourly report. This CTE categorize the most relevant hourly report type */
    select
        ihr.invoice_id,
        ihr.type,
        ihr.total,
        ihr.total_usd,
        fc.contract_aggregation,
        ihr.deposit_id is not null as is_hr_deposit,
        coalesce(
            ihr.type in (
                'management_fee', 'foreign_currency_contract_fee', 'anytime_payroll_fee', 'off_boarding_fee',
                'wework_access', 'health_insurance_fee', 'local_collection_fee', 'life_insurance_fee',
                'travel_insurance_monthly_subscription_fee', 'pension_fee', 'gp_legal_control_assistance_hours',
                'travel_insurance_annual_subscription_fee', 'wet_ink_fee', 'legal_fee',
                /* gp */
                'gp_payroll_employee_fee', 'gp_payroll_funding_fee', 'gp_payroll_onboarding_fee',
                'gp_offcycle_modifications_or_rerun_fee', 'gp_payroll_offboarding_fee', 'gp_add_on_fee',
                'gp_payroll_entity_setup_fee', 'gp_parallel_run_fee', 'gp_yearly_closing_fee',
                /* eor */
                'tax_ruling', 'non_statutory_employer_cost',
                /* hofy */
                'hofy_equipment_termination_fee', 'hofy_equipment_semiannual_subscription_fee', 'hofy_equipment_monthly_subscription_fee',
                /* mobility */
                'mobility_immigration_processing_fee', 'mobility_documentation_fee',
                'mobility_government_statutory_legal_fee', 'mobility_business_visa_travel_letter',
                'mobility_document_collection', 'mobility_document_preparation', 'mobility_expense_translation',
                'mobility_immigration_dependant', 'mobility_immigration_employer_transfer', 'mobility_immigration_renewal_extension',
                'mobility_immigration_work_permit', 'mobility_notification_change_of_employer', 'mobility_notification_general',
                'mobility_document_issuance', 'mobility_immigration_dependant_renewal', 'mobility_immigration_fast_track',
                'mobility_immigration_visa_cancellation', 'mobility_notification_prefecture', 'mobility_business_visa_document_preparation',
                'gp_non_automated_lodgements', 'gp_exceptional_matters_hours', 'gp_new_reports_and_modifications', 'gp_payroll_connect_fee'
            )
            or ihr.description in ('Extra management fee for local payment')
            /*  pension fee is ~15 USD, it can change slightly. If above 16 USD it will be employer cost, but they have the same type */
            or ihr.type = 'other' and upper(ihr.description) = 'MANAGEMENT FEE',
            false
        ) as is_revenue,
        coalesce(ihr.type in ('management_fee'), false) as is_revenue_management_fee,    /* extra, already in is_revenue. To calculate eor_exclusivity_fee */
        coalesce(ihr.type in ('gp_employee_funding', 'us_payroll_employee_funding', 'peo_employee_funding', 'eor_funding_statement'), false)
            as is_employee_funding,
        ihr.type in ('mobility_document_management', 'mobility_document_review') as is_mobility_document_management,
        case
            when fc.is_contract_ic then false
            when ci.type in ('PAYMENT', 'EOR_TERMINATION_OFFCYCLE') and ihr.type in ('g2n_net_pay') and is_hr_deposit = false then true
            when ihr.type in ('work') then true
            else false
        end as is_salary,
        case
            when ihr.type in ('employer_cost', 'signing_bonus_employer_cost') then true
            when ihr.type = 'pension' and ihr.amount > 16 then true
            when ihr.type = 'pension' and ihr.description = 'Pension contribution' then true
        end as is_hr_employer_cost_pension,
        case
            when fc.is_contract_ic then false /*if contractor, amount will to go contractor balance*/
            when ihr.type in ('employer_cost', 'signing_bonus_employer_cost') then true /*the code should consider it as an employer cost, no matter the ihr.status*/
            when ihr.status = 'not_payable' then false
            when ihr.type in ('pension') then true
            when is_hr_employer_cost_pension then true
            when ci.type in ('PAYMENT', 'EOR_TERMINATION_OFFCYCLE') and ihr.type in ('g2n_employer_contributions') and is_hr_deposit = false then true
            else false
        end as is_employer_cost,
        coalesce(ihr.status = 'not_payable' and is_hr_employer_cost_pension, false) as is_not_payable_cost,
        coalesce(ihr.type = 'gp_employee_funding' and ihr.status = 'not_payable', false) as is_not_payable_gp_funding,
        coalesce(ihr.type in ('gp_deposit', 'deposit'), false) as is_deposit,
        coalesce(
            ihr.type in ('mobility_expense_government_fees', 'mobility_government_statutory_legal_fee', 'mobility_uscis_premium_processing'), false
        ) as is_pass_through_expense,
        coalesce(ihr.type in ('local_tax_reimbursement_fee'), false) as is_expense,
        coalesce(ihr.type in ('gp_add_on_fee') and ihr.total < 0 and extract(year from ci.issued_at) <= 2024, false) as is_credit_at_child_level,
        case
            when ci.type = 'MOBILITY_OFFCYCLE' and ihr.type in ('mobility_uscis_premium_processing', 'mobility_immigration_consultation') then true
            when
                ci.type = 'GLOBAL_PAYROLL_FEES'
                and ihr.type in (
                    'gp_global_rerun_of_payroll_reports',
                    'gp_employee_agreements',
                    'gp_payroll_employee_service_fee',
                    'gp_payroll_fee_per_country',
                    'gp_payroll_software_fee'
                )
                then true
            else false
        end as is_mobility, /*these are hourly report items that are already in the revenue model*/
        coalesce(fc.is_contract_ic and ci.type = 'PAYMENT', false) as is_ic_payment_to_balance,
        coalesce(ihr.type in ('gp_deel_liability'), false) as is_gp_liability,

        coalesce(ci.type in ('PAYMENT', 'EOR_TERMINATION_OFFCYCLE') and ihr.type = 'severance' and is_hr_deposit = false, false) as is_eor_severance,
        coalesce(ci.type in ('PAYMENT', 'EOR_TERMINATION_OFFCYCLE') and ihr.type = 'accrued_holiday' and is_hr_deposit = false, false)
            as is_eor_accrued_holiday,
        coalesce(
            ci.type in ('PAYMENT', 'EOR_TERMINATION_OFFCYCLE', 'EOR_FIRST_PAYMENT', 'SIGNING_BONUS')
            and ihr.type in ('bonus', 'signing_bonus')
            and is_hr_deposit = false,
            false
        )
            as is_eor_bonus,
        coalesce(ci.type in ('PAYMENT', 'EOR_TERMINATION_OFFCYCLE') and ihr.type in ('allowance') and is_hr_deposit = false, false)
            as is_eor_allowance,
        coalesce(ci.type in ('PAYMENT', 'EOR_TERMINATION_OFFCYCLE') and ihr.type in ('13th_14th_month_salary') and is_hr_deposit = false, false)
            as is_eor_extra_month,
        coalesce(ihr.type in (
            'life_insurance', 'health_benefit', 'mental_health', 'health_allowance', 'life_insurance_plan_cost',
            'health_allowance_plan_cost',
            'mental_health_plan_cost',
            'accident_and_disability',
            'health_and_safety_training_cost',
            'health_benefit_plan_cost'
        ), false) as is_eor_health_allowance,
        coalesce(ihr.type in ('vat'), false) as is_vat

    from int_hourly_report as ihr
        left join int_finance_contracts as fc
            on ihr.contract_id = fc.contract_id
        left join int_child_invoices as ci
            on ihr.invoice_id = ci.invoice_id
),

base_hourly_report_type_breakdown as ( /* aggregating per child invoice id the hourly report types */
    select
        invoice_id,
        sum(iff(is_revenue, total, 0)) as revenue_lc,
        sum(iff(is_employee_funding and is_not_payable_gp_funding = false, total, 0)) as employee_funding_lc,
        sum(iff(is_revenue, total_usd, 0)) as revenue_usd,
        sum(iff(is_employee_funding and is_not_payable_gp_funding = false, total_usd, 0)) as employee_funding_usd,
        sum(iff(is_gp_liability, total, 0)) as gp_liability_lc,
        sum(iff(is_gp_liability, total_usd, 0)) as gp_liability_usd,
        sum(iff(is_salary, total, 0)) as salary_lc,
        sum(iff(is_salary, total_usd, 0)) as salary_usd,
        sum(iff(is_employer_cost, total, 0)) as employer_cost_lc,
        sum(iff(is_employer_cost, total_usd, 0)) as employer_cost_usd,
        sum(iff(is_deposit, total, 0)) as deposit_lc,
        sum(iff(is_deposit, total_usd, 0)) as deposit_usd,
        sum(iff(is_pass_through_expense, total, 0)) as pass_through_expense_lc,
        sum(iff(is_pass_through_expense, total_usd, 0)) as pass_through_expense_usd,
        sum(iff(is_credit_at_child_level, total, 0)) as credit_at_child_level_lc,
        sum(iff(is_credit_at_child_level, total_usd, 0)) as credit_at_child_level_usd,
        sum(iff(is_eor_severance, total, 0)) as eor_severance_lc,
        sum(iff(is_eor_severance, total_usd, 0)) as eor_severance_usd,
        sum(iff(is_eor_accrued_holiday, total, 0)) as eor_accrued_holiday_lc,
        sum(iff(is_eor_accrued_holiday, total_usd, 0)) as eor_accrued_holiday_usd,
        sum(iff(is_eor_bonus, total, 0)) as eor_bonus_lc,
        sum(iff(is_eor_bonus, total_usd, 0)) as eor_bonus_usd,
        sum(iff(is_eor_allowance, total, 0)) as eor_allowance_lc,
        sum(iff(is_eor_allowance, total_usd, 0)) as eor_allowance_usd,
        sum(iff(is_eor_extra_month, total, 0)) as eor_extra_month_lc,
        sum(iff(is_eor_extra_month, total_usd, 0)) as eor_extra_month_usd,

        /*part of the others_diff and unallocated_diff; not in the final model*/
        sum(iff(is_not_payable_cost, total, 0)) as not_payable_amount_lc,
        sum(iff(is_not_payable_cost, total_usd, 0)) as not_payable_amount_usd,
        sum(iff(is_mobility, total, 0)) as hr_mobility_lc,
        sum(iff(is_mobility, total_usd, 0)) as hr_mobility_usd,

        /*not in the final model, source will be the invoice line item*/
        sum(iff(is_expense, total, 0)) as expense_lc,
        sum(iff(is_expense, total_usd, 0)) as expense_usd,
        sum(
            iff(
                is_revenue = false
                and is_employee_funding = false
                and is_salary = false
                and is_employer_cost = false
                and is_deposit = false
                and is_mobility_document_management = false /* is a separate revenue, it's only exclude from this diff*/
                and is_pass_through_expense = false
                and is_expense = false
                and is_not_payable_cost = false
                and is_credit_at_child_level = false
                and is_mobility = false
                and is_ic_payment_to_balance = false
                and is_gp_liability = false
                and is_eor_severance = false
                and is_eor_accrued_holiday = false
                and is_eor_bonus = false
                and is_eor_allowance = false
                and is_eor_extra_month = false
                and is_eor_health_allowance = false
                and is_vat = false,
                total,
                0
            )
        ) as others_lc,
        sum(
            iff(
                is_revenue = false
                and is_employee_funding = false
                and is_salary = false
                and is_employer_cost = false
                and is_deposit = false
                and is_mobility_document_management = false
                and is_pass_through_expense = false
                and is_expense = false
                and is_not_payable_cost = false
                and is_credit_at_child_level = false
                and is_mobility = false
                and is_ic_payment_to_balance = false
                and is_gp_liability = false
                and is_eor_severance = false
                and is_eor_accrued_holiday = false
                and is_eor_bonus = false
                and is_eor_allowance = false
                and is_eor_extra_month = false
                and is_eor_health_allowance = false
                and is_vat = false,
                total_usd,
                0
            )
        ) as others_usd,
        sum(total) as total_amount_lc,
        sum(total_usd) as total_amount_usd,

        /* extra, already in revenue_lc/usd */
        sum(iff(is_revenue_management_fee, total, 0)) as management_fee_revenue_lc, /* to calculate eor_exclusivity_fee_lc */
        sum(iff(is_revenue_management_fee, total_usd, 0)) as management_fee_revenue_usd

    from base_hourly_report
    group by all
),

int_child_invoices_filtered as (
    select ci.*
    from int_child_invoices as ci
    where
        not exists (
            /* shield invoices have 2 invoices, this will remove the duplicate invoice:
            - will keep the payment_method = 'internal'
            - and remove the contractor_profile_id 94040
            */
            select 1
            from fintech_child_invoices_shield as sd_remove
            where ci.invoice_id = sd_remove.shield_child_invoice_id
        )
        and ci.status in ('paid', 'cancelled', 'refunded', 'skipped', 'processing', 'pending')
        and ci.amount > 0 /* saas fees */
),

int_child_invoices_filtered_union as ( /* filter and union all allowed invoices in the data model */
    /*  1. All invoices with payment statements */
    select *
    from int_child_invoices_filtered as ci
    where
        exists (
            select 1
            from payment_statements as ps
            where ci.parent_invoice_id = ps.invoice_id
        )

    union all

    /* 2.1 Invoices without payment statements:
        2.1.1 Internal (shield) child invoices in the new flow without a parent invoice
        2.1.2 Child invoices where Deel waived client fees; these should have invoice.type = 'IMPLEMENTATION_DELAY' */
    select ci.*
    from int_child_invoices_filtered as ci
    where
        not exists ( /* child without parent invoices */
            select 1
            from payment_statements as ps
            where ci.parent_invoice_id = ps.invoice_id
        )
        and
        (
            exists (
                select 1
                from fintech_child_invoices_shield as sd
                where ci.invoice_id = sd.invoice_id
            )
            or payment_method = 'dbc_credits'
        )

    union all

    /*2.2 Invoices without payment statements: Pending invoices
        2.2.1 child invoices with revenue
        2.2.2 Invoices that are 100% fee
        2.2.3 Invoices that the majority are 100% fee
        2.2.4 Outstanding balance invoices payment; this is needed to show the outstanding amount from a underpayment
    */
    select ci.*
    from int_child_invoices_filtered as ci
    where
        ci.status in ('pending')
        and not exists ( /* child without parent invoices */
            select 1
            from payment_statements as ps
            where ci.parent_invoice_id = ps.invoice_id
        )
        and
        (
            ci.type in ('PAYMENT', 'MOBILITY_OFFCYCLE', 'OFFICE_SOLUTION_SERVICE', 'EOR_TERMINATION_OFFCYCLE') and exists (
                select 1
                from base_revenue as rev
                where
                    ci.invoice_id = rev.invoice_id
                    and rev.total_revenue_lc > 0
            )
            or (
                ci.type in (
                    'EOR_MANAGEMENT_FEE',
                    'LATE_PAYMENT_FEE',
                    'ENGAGE_PLUGINS',
                    'IMPLEMENTATION_DELAY',
                    'US_PAYROLL_FEE',
                    'GLOBAL_PAYROLL_FEES',
                    'LEGAL_EQUITY',
                    'ENTITY_SETUP_SERVICE',
                    'LEGAL_CONSULTING',
                    'US_PAYROLL',
                    'SHIELD_PERCENTAGE_MANAGEMENT_FEE',
                    'SHIELD_STANDALONE_MANAGEMENT_FEE',
                    'NETX_FEE',
                    'GENERIC_ONE_OFF',
                    'MANAGED_HR',
                    'GP_FEE',
                    'DEEL_IT_SERVICE',
                    'DEEL_ATS'
                )
            )
            or (ci.type in ('PEO')) /* This is not 100% fees*/
            or (ci.contract_id = -217)
        )


),

child_invoices as ( /* select child invoices */
    select
        /*child invoices*/
        i.invoice_id,
        i.contract_id,
        i.contractor_profile_id,
        i.organization_id,
        i.parent_invoice_id,
        i.contractor_tx_id,
        i.status,
        i.currency,
        i.payment_currency,
        i.payment_method,
        i.amount,
        i.amount_usd,
        i.payment_amount,
        i.payment_amount_usd,
        i.exchange_fees,
        i.conversion_rate as fx_rate,
        i.payment_conversion_rate as fx_rate_payment,
        i.adjustment * -1 as adjustment_vat_parent_lc,
        adjustment_vat_parent_lc / i.conversion_rate as adjustment_vat_parent_usd,
        i.issued_at,
        i.paid_at,
        i.type,
        i._fivetran_synced,
        iff(i.type in ('PREPAID_BILLING_FUNDING_STATEMENT', 'PREPAID_BILLING'), i.amount, 0) as prepaid_funding_amount_lc,
        iff(i.type in ('PREPAID_BILLING_FUNDING_STATEMENT', 'PREPAID_BILLING'), i.amount_usd, 0) as prepaid_funding_amount_usd,

        /*contracts*/
        fc.contract_aggregation,
        fc.eor_contracts_exclusivity_end,

        /*calculated fields: booelans*/
        i.contract_id = -217 as is_outstanding_balance,
        i.contract_id = -251 as is_prepaid_funding_statement,
        sd.invoice_id is not null as is_shield_invoice,
        coalesce(cb.transaction_id is not null, false) as is_contractor_balances_invoice,
        coalesce(fc.eor_type = 'partner', false) as is_eor_contract_partner,
        i.status = 'refunded'
        and (
            (i.contract_id < 0 and i.contract_id != -229) /*usually negative contracts are for revenue, the -229 is an exception*/
            or i.type in ('SHIELD_PERCENTAGE_MANAGEMENT_FEE', 'GLOBAL_PAYROLL_FEES', 'MOBILITY_OFFCYCLE', 'US_PAYROLL_FEE')
        )
            as is_refunded_revenue, /*there are also cases for passthrough expense, where is not a revenue. The majority is revenue*/

        /*hourly report*/
        coalesce(h.revenue_lc, 0) as revenue_lc,
        coalesce(h.revenue_usd, 0) as revenue_usd,
        coalesce(h.employee_funding_lc, 0) as employee_funding_lc,
        coalesce(h.employee_funding_usd, 0) as employee_funding_usd,
        coalesce(h.gp_liability_lc, 0) as gp_liability_lc,
        coalesce(h.gp_liability_usd, 0) as gp_liability_usd,
        coalesce(h.salary_lc, 0) as salary_lc,
        coalesce(h.salary_usd, 0) as salary_usd,
        coalesce(h.employer_cost_lc, 0) as employer_cost_lc,
        coalesce(h.employer_cost_usd, 0) as employer_cost_usd,
        coalesce(h.eor_severance_lc, 0) as eor_severance_lc,
        coalesce(h.eor_severance_usd, 0) as eor_severance_usd,
        coalesce(h.eor_accrued_holiday_lc, 0) as eor_accrued_holiday_lc,
        coalesce(h.eor_accrued_holiday_usd, 0) as eor_accrued_holiday_usd,
        coalesce(h.eor_bonus_lc, 0) as eor_bonus_lc,
        coalesce(h.eor_bonus_usd, 0) as eor_bonus_usd,
        coalesce(h.eor_allowance_lc, 0) as eor_allowance_lc,
        coalesce(h.eor_allowance_usd, 0) as eor_allowance_usd,
        coalesce(h.eor_extra_month_lc, 0) as eor_extra_month_lc,
        coalesce(h.eor_extra_month_usd, 0) as eor_extra_month_usd,
        coalesce(h.total_amount_lc, 0) as total_amount_lc,
        coalesce(h.total_amount_usd, 0) as total_amount_usd,
        coalesce(h.others_lc, 0) as others_lc,
        coalesce(h.others_usd, 0) as others_usd,
        coalesce(h.credit_at_child_level_lc, 0) as credit_at_child_level_lc,
        coalesce(h.credit_at_child_level_usd, 0) as credit_at_child_level_usd,

        /*invoice line item*/
        li.local_tax_reimbursement_fee_lc,
        li.local_tax_reimbursement_fee_lc / i.conversion_rate as local_tax_reimbursement_fee_usd,
        coalesce(li.peo_payroll_cost_lc, sr.peo_payroll_cost_lc) as peo_payroll_cost_lc,
        coalesce(li.peo_payroll_cost_lc, sr.peo_payroll_cost_lc) / i.conversion_rate as peo_payroll_cost_usd,
        li.deel_it_deferred_revenue_lc,
        li.deel_it_deferred_revenue_lc / i.conversion_rate as deel_it_deferred_revenue_usd,

        /*shield*/
        sd.shield_issued_at as shield_issued_at,
        coalesce(sd.shield_parent_invoice_id, i.parent_invoice_id) as adjusted_parent_invoice_id,
        sd.shield_child_invoice_id,
        sd.shield_parent_invoice_id,
        sd.shield_contract_id,
        sd.shield_payment_method,
        sd.deel_shield_fee_lc as deel_shield_fee_lc,
        sd.deel_shield_fee_usd as deel_shield_fee_usd,
        sd.type as shield_type,
        sd.deel_shield_extra_fee_lc,
        sd.deel_shield_extra_fee_usd,

        /*calculated fields: numerics (using invoices, line items and hourly report)*/
        case
            when i.type in ('EOR_MANAGEMENT_FEE', 'PAYMENT') then li.eor_vat_amount_lc
            when i.type in ('GLOBAL_PAYROLL_FEES') then li.gp_vat_tax_lc
            when i.type in ('DEEL_IT_SERVICE') then li.deel_it_vat_lc
            else 0
        end as adjustment_vat_child_lc,
        adjustment_vat_child_lc / i.conversion_rate as adjustment_vat_child_usd,
        case
            when is_refunded_revenue then i.amount /* when the full invoice amount is a refunded revenue */
            when i.status = 'refunded' and i.type = 'PAYMENT' then coalesce(li.line_refunded_revenue_lc, 0) /*when only a portion of the invoice is a refunded revenue, from the invoice line item*/
            else 0
        end as refunded_revenue_lc,
        case
            when is_refunded_revenue then i.amount_usd
            when i.status = 'refunded' and i.type = 'PAYMENT' then coalesce(li.line_refunded_revenue_lc / i.conversion_rate, 0)
            else 0
        end as refunded_revenue_usd,
        iff(is_outstanding_balance, i.amount, 0) as outstanding_balance_lc,
        iff(is_outstanding_balance, i.amount_usd, 0) as outstanding_balance_usd,
        iff(is_prepaid_funding_statement, i.amount, 0) as prepaid_funding_statement_lc,
        iff(is_prepaid_funding_statement, i.amount_usd, 0) as prepaid_funding_statement_usd,

        /* eor_exclusivity_fee is when deel will not charge the eor management fee from the client, so it won't be in the revenue tables.
        but the management fee will be in the hourly report */
        case when i.issued_at <= fc.eor_contracts_exclusivity_end then coalesce(h.management_fee_revenue_lc, 0) else 0 end as eor_exclusivity_fee_lc,
        case when i.issued_at <= fc.eor_contracts_exclusivity_end then coalesce(h.management_fee_revenue_usd, 0) else 0 end
            as eor_exclusivity_fee_usd,

        case /* if it's a shield without parent_invoice_id, deposit amount is the sum of deposit and refund */
            when sd.type = 'shield_without_parent_invoice_id' then (sd.total_shield_deposit_lc + sd.total_shield_refund_usd)
            when i.type in ('EOR_DEPOSIT') then i.amount
            when is_shield_invoice then coalesce(h_shield.deposit_lc, 0)
            else coalesce(h.deposit_lc, 0)
        end as deposit_lc,
        case
            when sd.type = 'shield_without_parent_invoice_id' then (sd.total_shield_deposit_usd + sd.total_shield_refund_lc)
            when i.type in ('EOR_DEPOSIT') then i.amount_usd
            when is_shield_invoice then coalesce(h_shield.deposit_usd, 0)
            else coalesce(h.deposit_usd, 0)
        end as deposit_usd,
        case
            when fc.is_contract_ic = false then 0
            when cb.amount_local_currency is not null then cb.amount_local_currency /* Amount from the contractor balances transaction. This amount in payments.transactio should match with the amount from the invoice */
            when sd.type = 'shield_with_parent_invoice_id' and i.type != 'SHIELD_DEPOSIT' then i.amount /* if old shield and not shield_deposit, the full invoice amount is the amount to contractor balances */
            else sd.total_shield_service_lc
        end as to_contractor_balance_lc,
        case
            when fc.is_contract_ic = false then 0
            when cb.amount_usd is not null then cb.amount_usd
            when sd.type = 'shield_with_parent_invoice_id' and i.type != 'SHIELD_DEPOSIT' then i.amount_usd
            else sd.total_shield_service_usd
        end as to_contractor_balance_usd,
        case
            when i.status = 'refunded' then 0
            when coalesce(h.pass_through_expense_lc, 0) != 0 then coalesce(h.pass_through_expense_lc, 0) /* hourly report passthrough*/
            when i.type = 'US_PAYROLL' then coalesce(li.us_payroll_lc, 0) /* invoice line item passthrough*/
            else
                coalesce(li.office_solution_amount_lc, 0)
                + iff(i.type = 'MOBILITY_OFFCYCLE', coalesce(li.mobility_expense_amount_lc, 0), 0) /* invoice line item passthrough*/
        end as pass_through_expense_amount_lc,
        pass_through_expense_amount_lc / i.conversion_rate as pass_through_expense_amount_usd,

        /*Deferred revenue refers to amounts that has not yet been recognized in the revenue tables but will be recorded in the upcoming months.
        It is already included in the invoice and its recognition is spread over time. Deferred revenue follows a 12-month or 6-month recognition window, where each month 1/12 of the revenue is recognized*/
        iff(
            i.status = 'refunded',
            0,
            coalesce(li.total_12m_deffered_revenue_lc * greatest((12 - (datediff(month, i.issued_at, current_date) + 1)) / 12, 0), 0)
            + coalesce(li.total_6m_deffered_revenue_lc * greatest((6 - (datediff(month, i.issued_at, current_date) + 1)) / 6, 0), 0)
        ) as deferred_revenue_lc,
        deferred_revenue_lc / i.conversion_rate as deferred_revenue_usd,

        /* invoices that were uploaded manually in fact revenues, without the invoice_id. for these invoices we'll allocate the full invoice amount to manual_invoices_revenue_lc */
        case
            when i.status = 'refunded' then 0
            when i.type = 'LEGAL_CONSULTING' and i.issued_at < '2024-02-01' and sr.is_hr_consulting_fee then i.amount
            when
                i.type = 'LEGAL_CONSULTING' and i.issued_at < '2024-02-01' and sr.is_annual_hr_consulting_fee
                then -1 * i.amount * datediff(month, '2024-02-01', i.issued_at) / 12
            when i.type = 'LEGAL_EQUITY' and i.issued_at < '2024-02-01' then i.amount
            else 0
        end as manual_invoices_revenue_lc,
        manual_invoices_revenue_lc / i.conversion_rate as manual_invoices_revenue_usd


    from int_child_invoices_filtered_union as i
        left join int_contractor_balances_cumulative as cb
            on i.contractor_tx_id = cb.transaction_id
        left join fintech_child_invoices_shield as sd
            on i.invoice_id = sd.invoice_id
        left join base_hourly_report_type_breakdown as h
            on
                i.invoice_id = h.invoice_id
                and sd.invoice_id is null /* only applicable for deposit amount. Creating another join bellow to reduce iff statements in the query */
                and i.type not in ('EOR_DEPOSIT')
                and cb.transaction_id is null  /*if is amount from contractor_balances, force the hourly report fields to be 0*/
        left join base_hourly_report_type_breakdown as h_shield
            on
                i.invoice_id = h_shield.invoice_id
                and sd.invoice_id is not null /* only necessary for deposit amount */
                and i.type not in ('EOR_DEPOSIT')
                and cb.transaction_id is null
        left join int_finance_contracts as fc
            on i.contract_id = fc.contract_id
        left join fact_invoice_line_item as li
            on i.invoice_id = li.invoice_id
        left join service_reports as sr
            on i.invoice_id = sr.invoice_id
),

final as (
    select
        -- IDs
        i.invoice_id,
        i.contract_id,
        i.contractor_profile_id,
        i.organization_id,
        i.parent_invoice_id,
        i.adjusted_parent_invoice_id, /* adjusted parent invoice_id for shield invoices */
        i.contractor_tx_id,
        i.shield_child_invoice_id,
        i.shield_parent_invoice_id,
        i.shield_contract_id,
        -- Strings
        i.status,
        i.currency,
        i.payment_currency,
        i.payment_method,
        i.type,
        i.shield_payment_method,
        tms.provider,
        i.contract_aggregation,
        i.shield_type,
        -- Numerics
        i.amount,
        i.amount_usd,
        i.payment_amount,
        i.payment_amount_usd,
        i.exchange_fees,
        i.fx_rate,
        i.fx_rate_payment,
        i.adjustment_vat_parent_lc,
        i.adjustment_vat_child_lc,
        i.revenue_lc,
        i.revenue_usd,
        -- hourly report
        i.employee_funding_lc,
        i.employee_funding_usd,
        i.gp_liability_lc,
        i.gp_liability_usd,
        i.salary_lc,
        i.salary_usd,
        i.employer_cost_lc,
        i.employer_cost_usd,
        i.eor_severance_lc,
        i.eor_severance_usd,
        i.eor_accrued_holiday_lc,
        i.eor_accrued_holiday_usd,
        i.eor_bonus_lc,
        i.eor_bonus_usd,
        i.eor_allowance_lc,
        i.eor_allowance_usd,
        i.eor_extra_month_lc,
        i.eor_extra_month_usd,
        i.deposit_lc,
        i.deposit_usd,
        i.others_lc,
        i.others_usd,
        coalesce(i.to_contractor_balance_usd, 0) as to_contractor_balance_usd,
        coalesce(i.to_contractor_balance_lc, 0) as to_contractor_balance_lc,
        coalesce(i.peo_payroll_cost_lc, 0) as peo_payroll_cost_lc,
        coalesce(i.peo_payroll_cost_usd, 0) as peo_payroll_cost_usd,
        coalesce(i.deel_it_deferred_revenue_lc, 0) as deel_it_deferred_revenue_lc,
        coalesce(i.deel_it_deferred_revenue_usd, 0) as deel_it_deferred_revenue_usd,
        coalesce(i.prepaid_funding_amount_lc, 0) as prepaid_funding_amount_lc,
        coalesce(i.prepaid_funding_amount_lc, 0) as prepaid_funding_amount_usd,
        coalesce(i.pass_through_expense_amount_lc, 0) as pass_through_expense_amount_lc,
        coalesce(i.pass_through_expense_amount_usd, 0) as pass_through_expense_amount_usd,
        coalesce(i.credit_at_child_level_lc, 0) as credit_at_child_level_lc,
        coalesce(i.credit_at_child_level_usd, 0) as credit_at_child_level_usd,
        coalesce(i.deferred_revenue_lc, 0) as deferred_revenue_lc,
        coalesce(i.deferred_revenue_lc, 0) as deferred_revenue_usd,

        -- revenue
        coalesce(i.refunded_revenue_lc, 0) as refunded_revenue_lc,
        coalesce(i.refunded_revenue_usd, 0) as refunded_revenue_usd,
        coalesce(i.manual_invoices_revenue_lc, 0) as manual_invoices_revenue_lc,
        coalesce(i.manual_invoices_revenue_usd, 0) as manual_invoices_revenue_usd,
        coalesce(i.local_tax_reimbursement_fee_usd, 0) as local_tax_reimbursement_fee_usd,
        coalesce(i.local_tax_reimbursement_fee_lc, 0) as local_tax_reimbursement_fee_lc,
        coalesce(i.outstanding_balance_lc, 0) as outstanding_balance_lc,
        coalesce(i.outstanding_balance_usd, 0) as outstanding_balance_usd,
        coalesce(i.prepaid_funding_statement_lc, 0) as prepaid_funding_statement_lc,
        coalesce(i.prepaid_funding_statement_usd, 0) as prepaid_funding_statement_usd,
        coalesce(i.deel_shield_fee_lc, 0) as deel_shield_fee_lc,
        coalesce(i.deel_shield_fee_usd, 0) as deel_shield_fee_usd,
        coalesce(r.deel_shield_fee_lc, 0) as deel_shield_fee_pct_mngmt_lc,
        coalesce(r.deel_shield_fee_usd, 0) as deel_shield_fee_pct_mngmt_usd,
        coalesce(i.deel_shield_extra_fee_lc, 0) as deel_shield_extra_fee_lc,
        coalesce(i.deel_shield_extra_fee_usd, 0) as deel_shield_extra_fee_usd,
        coalesce(r.late_payment_fee_lc, 0) as late_payment_fee_lc,
        coalesce(r.late_payment_fee_usd, 0) as late_payment_fee_usd,
        coalesce(r.netx_service_fee_lc, 0) as netx_service_fee_lc,
        coalesce(r.netx_service_fee_usd, 0) as netx_service_fee_usd,
        coalesce(r.contractor_saas_fees_revenue_lc, 0) as contractor_saas_fees_revenue_lc,
        coalesce(r.contractor_saas_fees_revenue_usd, 0) as contractor_saas_fees_revenue_usd,
        coalesce(r.contractor_service_fees_revenue_lc, 0) as contractor_service_fees_revenue_lc,
        coalesce(r.contractor_service_fees_revenue_usd, 0) as contractor_service_fees_revenue_usd,
        coalesce(r.other_contractor_revenue_lc, 0) as other_contractor_revenue_lc,
        coalesce(r.other_contractor_revenue_usd, 0) as other_contractor_revenue_usd,

        coalesce(r.eor_management_fee_lc, 0) as eor_management_fee_lc,
        coalesce(r.eor_management_fee_usd, 0) as eor_management_fee_usd,
        coalesce(r.eor_benefits_admin_lc, 0) as eor_benefits_admin_lc,
        coalesce(r.eor_benefits_admin_usd, 0) as eor_benefits_admin_usd,
        coalesce(r.eor_benefits_share_lc, 0) as eor_benefits_share_lc,
        coalesce(r.eor_benefits_share_usd, 0) as eor_benefits_share_usd,
        coalesce(r.eor_benefit_premium_lc, 0) as eor_benefit_premium_lc,
        coalesce(r.eor_benefit_premium_usd, 0) as eor_benefit_premium_usd,
        coalesce(r.eor_offboarding_fee_lc, 0) as eor_offboarding_fee_lc,
        coalesce(r.eor_offboarding_fee_usd, 0) as eor_offboarding_fee_usd,
        /* when eor_type = 'partner', there's a revenue share with the partner.
         it's calculated using the eor_management_commission */
        coalesce(
            iff(i.is_eor_contract_partner, r.eor_management_fee_lc * div0((1 - er.eor_management_commission), er.eor_management_commission), 0), 0
        ) as eor_partner_fee_lc,
        coalesce(
            iff(i.is_eor_contract_partner, r.eor_management_fee_usd * div0((1 - er.eor_management_commission), er.eor_management_commission), 0), 0
        ) as eor_partner_fee_usd,
        coalesce(i.eor_exclusivity_fee_lc, 0) as eor_exclusivity_fee_lc,
        coalesce(i.eor_exclusivity_fee_usd, 0) as eor_exclusivity_fee_usd,
        coalesce(r.eor_health_safety_training_fee_lc, 0) as eor_health_safety_training_fee_lc,
        coalesce(r.eor_health_safety_training_fee_usd, 0) as eor_health_safety_training_fee_usd,
        coalesce(r.other_eor_revenue_lc, 0) as other_eor_revenue_lc,
        coalesce(r.other_eor_revenue_usd, 0) as other_eor_revenue_usd,
        coalesce(r.eor_immigration_services_lc, 0) as eor_immigration_services_lc,
        coalesce(r.eor_immigration_services_usd, 0) as eor_immigration_services_usd,
        coalesce(r.total_gp_revenue_lc, 0) as total_gp_revenue_lc,
        coalesce(r.total_gp_revenue_usd, 0) as total_gp_revenue_usd,
        coalesce(r.us_payroll_fee_lc, 0) as us_payroll_fee_lc,
        coalesce(r.us_payroll_fee_usd, 0) as us_payroll_fee_usd,
        coalesce(r.mobility_fee_lc, 0) as mobility_fee_lc,
        coalesce(r.mobility_fee_usd, 0) as mobility_fee_usd,
        coalesce(r.peo_fee_lc, 0) as peo_fee_lc,
        coalesce(r.peo_fee_usd, 0) as peo_fee_usd,
        coalesce(r.travel_insurance_revenue_lc, 0) as travel_insurance_revenue_lc,
        coalesce(r.travel_insurance_revenue_usd, 0) as travel_insurance_revenue_usd,
        coalesce(r.wework_access_fee_revenue_lc, 0) as wework_access_fee_revenue_lc,
        coalesce(r.wework_access_fee_revenue_usd, 0) as wework_access_fee_revenue_usd,
        coalesce(r.hofy_equipment_revenue_lc, 0) as hofy_equipment_revenue_lc,
        coalesce(r.hofy_equipment_revenue_usd, 0) as hofy_equipment_revenue_usd,
        coalesce(r.deel_it_revenue_lc, 0) as deel_it_revenue_lc,
        coalesce(r.deel_it_revenue_usd, 0) as deel_it_revenue_usd,
        coalesce(r.premium_revenue_lc, 0) as premium_revenue_lc,
        coalesce(r.premium_revenue_usd, 0) as premium_revenue_usd,
        coalesce(r.backgroup_checks_revenue_lc, 0) as backgroup_checks_revenue_lc,
        coalesce(r.backgroup_checks_revenue_usd, 0) as backgroup_checks_revenue_usd,
        coalesce(r.eor_termination_fee_lc, 0) as eor_termination_fee_lc,
        coalesce(r.eor_termination_fee_usd, 0) as eor_termination_fee_usd,
        coalesce(r.global_hr_consulting_fee_lc, 0) as global_hr_consulting_fee_lc,
        coalesce(r.global_hr_consulting_fee_usd, 0) as global_hr_consulting_fee_usd,
        coalesce(r.equity_fee_lc, 0) as equity_fee_lc,
        coalesce(r.equity_fee_usd, 0) as equity_fee_usd,
        coalesce(r.deel_engage_fee_lc, 0) as deel_engage_fee_lc,
        coalesce(r.deel_engage_fee_usd, 0) as deel_engage_fee_usd,
        coalesce(r.consulting_services_fee_lc, 0) as consulting_services_fee_lc,
        coalesce(r.consulting_services_fee_usd, 0) as consulting_services_fee_usd,
        coalesce(r.custom_domain_dpa_equipment_fee_lc, 0) as custom_domain_dpa_equipment_fee_lc,
        coalesce(r.custom_domain_dpa_equipment_fee_usd, 0) as custom_domain_dpa_equipment_fee_usd,
        coalesce(r.other_revenue_lc, 0) as other_revenue_lc,
        coalesce(r.other_revenue_usd, 0) as other_revenue_usd,
        i.amount - (
            -- hourly report
            coalesce(i.employee_funding_lc, 0)
            + coalesce(i.gp_liability_lc, 0)
            + coalesce(i.salary_lc, 0)
            + coalesce(i.employer_cost_lc, 0)
            + coalesce(i.eor_severance_lc, 0)

            + coalesce(i.eor_accrued_holiday_lc, 0)
            + coalesce(i.eor_bonus_lc, 0)
            + coalesce(i.deposit_lc, 0)
            + coalesce(i.eor_allowance_lc, 0)
            + coalesce(i.eor_extra_month_lc, 0)
            + coalesce(i.to_contractor_balance_lc, 0)
            + coalesce(i.credit_at_child_level_lc, 0)
            + coalesce(i.others_lc, 0)

            -- invoice
            + coalesce(i.adjustment_vat_parent_lc, 0)
            + coalesce(i.peo_payroll_cost_lc, 0)
            + coalesce(i.deel_it_deferred_revenue_lc, 0)
            + coalesce(i.prepaid_funding_amount_lc, 0)
            + coalesce(i.adjustment_vat_child_lc, 0)
            + coalesce(refunded_revenue_lc, 0)
            + coalesce(i.manual_invoices_revenue_lc, 0)
            + coalesce(i.local_tax_reimbursement_fee_lc, 0)
            + coalesce(outstanding_balance_lc, 0)
            + coalesce(prepaid_funding_statement_lc, 0)
            + coalesce(i.pass_through_expense_amount_lc, 0)
            + coalesce(i.deferred_revenue_lc, 0)
            + coalesce(eor_partner_fee_lc, 0)
            + coalesce(i.eor_exclusivity_fee_lc, 0)

            -- revenue
            + coalesce(r.late_payment_fee_lc, 0)
            + coalesce(r.contractor_saas_fees_revenue_lc, 0)
            + coalesce(r.netx_service_fee_lc, 0)
            + coalesce(r.contractor_service_fees_revenue_lc, 0)
            + coalesce(r.other_contractor_revenue_lc, 0)

            + coalesce(r.eor_management_fee_lc, 0)
            + coalesce(r.eor_benefits_admin_lc, 0)
            + coalesce(r.eor_benefits_share_lc, 0)
            + coalesce(r.eor_benefit_premium_lc, 0)
            + coalesce(r.eor_offboarding_fee_lc, 0)

            + coalesce(r.eor_health_safety_training_fee_lc, 0)
            + coalesce(r.other_eor_revenue_lc, 0)
            + coalesce(r.eor_immigration_services_lc, 0)
            + coalesce(r.total_gp_revenue_lc, 0)
            + coalesce(r.us_payroll_fee_lc, 0)
            + coalesce(r.mobility_fee_lc, 0)
            + coalesce(r.peo_fee_lc, 0)
            + coalesce(r.travel_insurance_revenue_lc, 0)
            + coalesce(r.wework_access_fee_revenue_lc, 0)
            + coalesce(r.hofy_equipment_revenue_lc, 0)
            + coalesce(r.deel_it_revenue_lc, 0)
            + coalesce(r.premium_revenue_lc, 0)
            + coalesce(r.backgroup_checks_revenue_lc, 0)
            + coalesce(r.eor_termination_fee_lc, 0)
            + coalesce(r.global_hr_consulting_fee_lc, 0)
            + coalesce(r.equity_fee_lc, 0)
            + coalesce(r.deel_engage_fee_lc, 0)
            + coalesce(r.deel_shield_fee_lc, 0)
            + coalesce(r.consulting_services_fee_lc, 0)
            + coalesce(r.custom_domain_dpa_equipment_fee_lc, 0)
            + coalesce(r.other_revenue_lc, 0)
        ) as unallocated_diff_lc,
        i.amount_usd - (
            -- hourly report
            coalesce(i.employee_funding_usd, 0)
            + coalesce(i.gp_liability_usd, 0)
            + coalesce(i.salary_usd, 0)
            + coalesce(i.employer_cost_usd, 0)
            + coalesce(i.eor_severance_usd, 0)
            + coalesce(i.eor_accrued_holiday_usd, 0)
            + coalesce(i.eor_bonus_usd, 0)
            + coalesce(i.eor_allowance_usd, 0)
            + coalesce(i.eor_extra_month_usd, 0)
            + coalesce(i.deposit_usd, 0)
            + coalesce(i.to_contractor_balance_usd, 0)
            + coalesce(i.credit_at_child_level_usd, 0)
            + coalesce(i.others_usd, 0)

            -- invoice
            + coalesce(i.adjustment_vat_parent_usd, 0)
            + coalesce(i.peo_payroll_cost_usd, 0)
            + coalesce(i.deel_it_deferred_revenue_usd, 0)
            + coalesce(i.prepaid_funding_amount_usd, 0)
            + coalesce(i.adjustment_vat_child_usd, 0)
            + coalesce(refunded_revenue_usd, 0)
            + coalesce(i.manual_invoices_revenue_usd, 0)
            + coalesce(i.local_tax_reimbursement_fee_usd, 0)
            + coalesce(outstanding_balance_usd, 0)
            + coalesce(prepaid_funding_statement_usd, 0)
            + coalesce(i.pass_through_expense_amount_usd, 0)
            + coalesce(i.deferred_revenue_lc, 0)
            + coalesce(eor_partner_fee_usd, 0)
            + coalesce(i.eor_exclusivity_fee_usd, 0)
            -- revenue
            + coalesce(r.late_payment_fee_usd, 0)
            + coalesce(r.netx_service_fee_usd, 0)
            + coalesce(r.contractor_saas_fees_revenue_usd, 0)
            + coalesce(r.contractor_service_fees_revenue_usd, 0)
            + coalesce(r.other_contractor_revenue_usd, 0)

            + coalesce(r.eor_management_fee_usd, 0)
            + coalesce(r.eor_benefits_admin_usd, 0)
            + coalesce(r.eor_benefits_share_usd, 0)
            + coalesce(r.eor_benefit_premium_usd, 0)
            + coalesce(r.eor_offboarding_fee_usd, 0)
            + coalesce(r.eor_health_safety_training_fee_usd, 0)
            + coalesce(r.other_eor_revenue_usd, 0)
            + coalesce(r.eor_immigration_services_usd, 0)
            + coalesce(r.total_gp_revenue_usd, 0)
            + coalesce(r.us_payroll_fee_usd, 0)
            + coalesce(r.mobility_fee_usd, 0)
            + coalesce(r.peo_fee_usd, 0)
            + coalesce(r.travel_insurance_revenue_usd, 0)
            + coalesce(r.wework_access_fee_revenue_usd, 0)
            + coalesce(r.hofy_equipment_revenue_usd, 0)
            + coalesce(r.deel_it_revenue_usd, 0)
            + coalesce(r.premium_revenue_usd, 0)
            + coalesce(r.backgroup_checks_revenue_usd, 0)
            + coalesce(r.eor_termination_fee_usd, 0)
            + coalesce(r.global_hr_consulting_fee_usd, 0)
            + coalesce(r.equity_fee_usd, 0)
            + coalesce(r.deel_engage_fee_usd, 0)
            + coalesce(r.deel_shield_fee_usd, 0)
            + coalesce(r.consulting_services_fee_usd, 0)
            + coalesce(r.custom_domain_dpa_equipment_fee_usd, 0)
            + coalesce(r.other_revenue_usd, 0)
        ) as unallocated_diff_usd,
        -- Booleans
        coalesce(abs(unallocated_diff_lc) < 1, false) as is_amount_lc_consistent,
        coalesce(abs(unallocated_diff_usd) < 1, false) as is_amount_usd_consistent,
        i.is_contractor_balances_invoice,
        i.is_eor_contract_partner,
        -- Dates
        -- Timestamps
        i.issued_at,
        i.shield_issued_at,
        i.paid_at,
        coalesce(sr.service_period_at, i.issued_at) as service_period_at,
        i._fivetran_synced
        -- Semi-structured data

    from
        child_invoices as i
        left join base_revenue as r
            on i.invoice_id = r.invoice_id
        left join eor_partner_management_fee_revenue as er
            on i.invoice_id = er.invoice_id
        left join base_tms as tms
            on i.parent_invoice_id = tms.invoice_id
        left join most_recent_service_reports as sr
            on i.invoice_id = sr.invoice_id
)

select *
from final
