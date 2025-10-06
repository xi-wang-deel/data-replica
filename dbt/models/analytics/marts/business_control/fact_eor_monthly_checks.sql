--fact_eor_monthly_checks.sql
{{
  config(
    materialized = 'view',
    database = env_var ('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'business_control',
    tags = ['daily', 'business_control'],
) }}

with final as (
    select
        unique_key,
        analyzed_month,
        contract_creation_date,
        contract_effective_date,
        contract_completion_date,
        contract_id,
        contract_oid,
        contract_status,
        eor_type,
        country,
        deel_region,
        organization_id,
        invoice_id,
        invoice_issued_date,
        payment_cycle_start,
        payment_cycle_end,
        currency,
        invoice_fx_rate,
        eor_management_commission,
        exclusivity_end,
        organization_name,
        termination_type,
        total_eor_original_amount,
        total_eor_usd_amount,
        original_management_fee,
        contract_mgmt_fee,
        payment_management_fee_usd,
        invoice_management_fee_usd,
        mgmt_fee_impact_usd,
        salary_check,
        management_fee_check,
        payment_fx_check,
        invoice_fx_check,
        contract_category
    from {{ ref('int_eor_monthly_checks') }}
)

select * from final
