{{
  config(
    materialized = 'view',
    database = env_var ('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'business_control',
    tags = ['hourly', 'business_control'],
) }}

with final as (

    select
        month,
        team_id,
        contract_id,
        company_name,
        contract_type,
        organization_id,
        contract_oid,
        invoice_id,
        invoice_created_at,
        invoice_issued_at,
        saas_fee_pricing,
        saas_fee_contract_amount,
        charged_saas_fee,
        description,
        total_impact,
        standard_price_deviation,
        checking_flag,
        month_description
    from {{ ref('fact_ongoing_contractor_monthly_checks') }}

    union all

    select
        month,
        team_id,
        contract_id,
        company_name,
        contract_type,
        organization_id,
        contract_oid,
        invoice_id,
        invoice_created_at,
        invoice_issued_at,
        saas_fee_pricing,
        saas_fee_contract_amount,
        charged_saas_fee,
        description,
        total_impact,
        standard_price_deviation,
        checking_flag,
        month_description
    from {{ ref('fact_payg_contractor_monthly_checks') }}
)

    select * from final
