-- stg_external_tables__invoice_summary_reports_extracted.sql

{{
  config(
    materialized = 'table',
    unique_key = 'primary_key',
    schema = 'external_tables',
    tags = ['daily'],
    enabled = false
  )
}}

with summary_reports_source as (
    select *
    from {{ source('external_tables', 'invoice_summary_reports') }}
    where
        report = 'invoices'
),

summary_reports as (
    select
        invoice.value['invoiceId']['sourceValue']::text as invoice_oid,
        sr.data['requestContext']['organization']['id']::number as organization_id,
        sr.file_name,
        invoice.index,
        sr.data['output']['limit']::number as row_limit,
        sr.data['output']['description']::text as description,
        invoice.value['status']['sourceValue']::text as status,
        coalesce(invoice.value['accruedHoliday']['sourceValue']['value']::float, 0) as accrued_holiday_amount,
        coalesce(invoice.value['additionalFee']['sourceValue']['value']::float, 0) as additional_fee_amount,
        coalesce(invoice.value['allowance']['sourceValue']['value']::float, 0) as allowance_amount,
        coalesce(invoice.value['anytimePayrollFee']['sourceValue']['value']::float, 0) as anytime_payroll_fee_amount,
        coalesce(invoice.value['bonus']['sourceValue']['value']::float, 0) as bonus_amount,
        coalesce(invoice.value['commissions']['sourceValue']['value']::float, 0) as commissions_amount,
        coalesce(invoice.value['deductions']['sourceValue']['value']::float, 0) as deductions_amount,
        coalesce(invoice.value['deelFees']['sourceValue']['value']::float, 0) as deel_fees_amount,
        coalesce(invoice.value['deposit']['sourceValue']['value']::float, 0) as deposit_amount,
        coalesce(invoice.value['employerCost']['sourceValue']['value']::float, 0) as employer_cost_amount,
        coalesce(invoice.value['eorForeignCurrencyFees']['sourceValue']['value']::float, 0) as eor_foreign_currency_fees_amount,
        coalesce(invoice.value['eorHealthInsuranceFees']['sourceValue']['value']::float, 0) as eor_health_insurance_fees_amount,
        coalesce(invoice.value['eorHofyEquipmentFees']['sourceValue']['value']::float, 0) as eor_hofy_equipment_fees,
        coalesce(invoice.value['eorLifeInsuranceFees']['sourceValue']['value']::float, 0) as eor_life_insurance_fees,
        coalesce(invoice.value['eorManagementFees']['sourceValue']['value']::float, 0) as eor_management_fees,
        coalesce(invoice.value['eorOffBoardingFees']['sourceValue']['value']::float, 0) as eor_off_boarding_fees,
        coalesce(invoice.value['eorPensionFees']['sourceValue']['value']::float, 0) as eor_pension_fees,
        coalesce(invoice.value['eorSetupFees']['sourceValue']['value']::float, 0) as eor_setup_fees,
        coalesce(invoice.value['eorWetInkFees']['sourceValue']['value']::float, 0) as eor_wet_ink_fees,
        coalesce(invoice.value['expenses']['sourceValue']['value']::float, 0) as expenses_amount,
        coalesce(invoice.value['fundingAmount']['sourceValue']['value']::float, 0) as funding_amount,
        coalesce(invoice.value['healthAllowance']['sourceValue']['value']::float, 0) as health_allowance,
        coalesce(invoice.value['healthBenefit']['sourceValue']['value']::float, 0) as health_benefit,
        coalesce(invoice.value['healthInsuranceFee']['sourceValue']['value']::float, 0) as health_insurance_fee,
        coalesce(invoice.value['managementFee']['sourceValue']['value']::float, 0) as management_fee,
        coalesce(invoice.value['offboardingFee']['sourceValue']['value']::float, 0) as offboarding_fee,
        coalesce(invoice.value['otherItems']['sourceValue']['value']::float, 0) as other_items_amount,
        coalesce(invoice.value['overtime']['sourceValue']['value']::float, 0) as overtime_amount,
        coalesce(invoice.value['pension']['sourceValue']['value']::float, 0) as pension_amount,
        coalesce(invoice.value['pensionFee']['sourceValue']['value']::float, 0) as pension_fee,
        coalesce(invoice.value['proRata']['sourceValue']['value']::float, 0) as pro_rata_amount,
        coalesce(invoice.value['setupFee']['sourceValue']['value']::float, 0) as setup_fee,
        coalesce(invoice.value['severance']['sourceValue']['value']::float, 0) as severance_amount,
        coalesce(invoice.value['shieldContractorCosts']['sourceValue']['value']::float, 0) as shield_contractor_costs,
        coalesce(invoice.value['signingBonus']['sourceValue']['value']::float, 0) as signing_bonus,
        coalesce(invoice.value['taxes']['sourceValue']['value']::float, 0) as taxes_amount,
        coalesce(invoice.value['tax_ruling']['sourceValue']['value']::float, 0) as tax_ruling,
        coalesce(invoice.value['vatAdjustment']['sourceValue']['value']::float, 0) as vat_adjustment,
        coalesce(invoice.value['weWorkAccessFees']['sourceValue']['value']::float, 0) as we_work_access_fees,
        coalesce(invoice.value['withholdingTax']['sourceValue']['value']::float, 0) as withholding_tax_amount,
        coalesce(invoice.value['work']['sourceValue']['value']::float, 0) as work_amount,
        coalesce(invoice.value['total']['sourceValue']['value']::float, 0) as total_amount,
        sr.created_at
    from summary_reports_source as sr,
        lateral flatten(sr.data['output']['rows']) as invoice
    where sr.report = 'invoices'
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['file_name', 'index']) }}
            as primary_key,
        invoice_oid,
        organization_id,
        index,
        -- Strings
        file_name,
        status,
        description,
        -- Numerics
        row_limit,
        accrued_holiday_amount,
        additional_fee_amount,
        allowance_amount,
        anytime_payroll_fee_amount,
        bonus_amount,
        commissions_amount,
        deductions_amount,
        deel_fees_amount,
        deposit_amount,
        employer_cost_amount,
        eor_foreign_currency_fees_amount,
        eor_health_insurance_fees_amount,
        eor_hofy_equipment_fees,
        eor_life_insurance_fees,
        eor_management_fees,
        eor_off_boarding_fees,
        eor_pension_fees,
        eor_setup_fees,
        eor_wet_ink_fees,
        expenses_amount,
        funding_amount,
        health_allowance,
        health_benefit,
        health_insurance_fee,
        management_fee,
        offboarding_fee,
        other_items_amount,
        overtime_amount,
        pension_amount,
        pension_fee,
        pro_rata_amount,
        setup_fee,
        severance_amount,
        shield_contractor_costs,
        signing_bonus,
        taxes_amount,
        tax_ruling,
        vat_adjustment,
        we_work_access_fees,
        withholding_tax_amount,
        work_amount,
        total_amount,
        -- Booleans
        -- Dates
        -- Timestamps
        created_at
        -- Semi-structured data
    from summary_reports
)

select *
from final
