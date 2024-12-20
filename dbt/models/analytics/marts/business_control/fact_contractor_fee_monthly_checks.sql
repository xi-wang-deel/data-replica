--fact_contractor_fee_monthly_checks.sql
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
        saas_fee_contract_amount,
        charged_saas_fee,
        description,
        total_impact,
        standard_price_deviation,
        checking_flag,
        month_description
    from {{ ref('int_ongoing_contractor_monthly_checks') }}

    union all

    select
        unique_key,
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
        saas_fee_contract_amount,
        charged_saas_fee,
        description,
        total_impact,
        standard_price_deviation,
        checking_flag,
        month_description
    from {{ ref('int_payg_contractor_monthly_checks') }}
)

select * from final
