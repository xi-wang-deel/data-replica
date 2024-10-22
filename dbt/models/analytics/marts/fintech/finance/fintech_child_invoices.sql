-- fintech_child_invoices.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly']
) }}

with final as (
    select
        -- IDs
        invoice_id,
        contract_id,
        contractor_profile_id,
        organization_id,
        parent_invoice_id,
        adjusted_parent_invoice_id,
        contractor_tx_id,
        shield_child_invoice_id,
        shield_parent_invoice_id,
        shield_contract_id,
        -- Strings
        status,
        currency,
        payment_currency,
        payment_method,
        type,
        shield_payment_method,
        provider,
        contract_aggregation,
        -- Numerics
        amount,
        amount_usd,
        payment_amount,
        payment_amount_usd,
        exchange_fees,
        fx_rate,
        fx_rate_payment,
        adjustment_vat,
        employee_funding_lc,
        employee_funding_usd,
        salary_lc,
        salary_usd,
        employer_cost_lc,
        employer_cost_usd,
        deposit_lc,
        deposit_usd,
        to_contractor_balance_lc,
        to_contractor_balance_usd,
        others_lc,
        others_usd,
        refunded_revenue_lc,
        refunded_revenue_usd,
        deel_shield_fee_lc,
        deel_shield_fee_usd,
        deel_shield_extra_fee_lc,
        deel_shield_extra_fee_usd,
        contractor_saas_fees_revenue_lc,
        contractor_saas_fees_revenue_usd,
        contractor_service_fees_revenue_lc,
        contractor_service_fees_revenue_usd,
        eor_management_fee_lc,
        eor_management_fee_usd,
        eor_benefits_admin_lc,
        eor_benefits_admin_usd,
        eor_benefits_share_lc,
        eor_benefits_share_usd,
        eor_offboarding_fee_lc,
        eor_offboarding_fee_usd,
        eor_partner_fee_lc,
        eor_partner_fee_usd,
        eor_exclusivity_fee_lc,
        eor_exclusivity_fee_usd,
        other_eor_revenue_lc,
        other_eor_revenue_usd,
        eor_immigration_services_lc,
        eor_immigration_services_usd,
        total_gp_revenue_lc,
        total_gp_revenue_usd,
        travel_insurance_revenue_lc,
        travel_insurance_revenue_usd,
        wework_access_fee_revenue_lc,
        wework_access_fee_revenue_usd,
        hofy_equipment_revenue_lc,
        hofy_equipment_revenue_usd,
        premium_revenue_lc,
        premium_revenue_usd,
        backgroup_checks_revenue_lc,
        backgroup_checks_revenue_usd,
        amount_diff_lc,
        amount_diff_usd,
        -- Booleans
        is_amount_lc_consistent,
        is_amount_usd_consistent,
        is_contractor_balances_invoice,
        is_eor_contract_partner,
        -- Dates
        -- Timestamps
        issued_at,
        paid_at,
        _fivetran_synced
        -- Semi-structured data
    from {{ ref('int_fintech_child_invoices') }}
)

select *
from final
