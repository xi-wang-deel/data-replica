-- data_science_credit_control

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_science',
    tags = ['ds_monthly']
) }}

with final as (
    select
        unique_key,
        analysed_month,
        legal_entity_id,

        -- Enitity details
        count_eor_contracts_ever,

        -- Org details
        company_segment,

        -- Contract details 
        count_total_contracts_active,
        count_eor_contracts_active,
        count_cor_contracts_active,
        count_gp_contracts_active,
        count_peo_contracts_active,

        -- EOR invoices details
        avg_days_to_pay,
        count_paid_eor_invoices,
        count_overdue_eor_invoices,
        total_issued_eor_usd,
        total_overdue_eor_usd,
        pct_overdue_usd,
        pct_l6m_overdue_usd,


        -- Creditsafe details
        credit_score_cleaned,
        credit_limit_usd,
        has_insurance,

        -- Other features
        country_risk_value,
        is_high_risk_industry,

        -- Deposit details
        sum_deposit_amount_usd,
        avg_l6m_monthly_burn_usd,

        -- Bad tags
        is_bad_debt_60d,

        -- EOR debt details
        sum_eom_eor_debt_usd, -- debt approximation including before October 2024
        c_has_more_than_90_days_overdue_eor_invoices,
        c_has_more_than_60_days_overdue_eor_invoices,
        c_has_more_than_30_days_overdue_eor_invoices,
        c_has_more_than_15_days_overdue_eor_invoices,

        -- Payment details
        tenure_months,

        -- Terminations details
        count_contracts_w_terminations,

        -- Client details

        -- Custom entity debt status
        first_month_w_bad_debt_60d,
        is_target_row_60d
    from {{ ref('int_data_science_credit_control') }}
)

select * from final
