-- gainsight_organizations

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'gainsight',
    tags = ['gainsight']
) }}

with source_with_active_flag as (
    select
        *,
        boolor_agg(dbt_valid_to is null) over (partition by organization_id) as has_active_record
    from {{ ref('export__gainsight_organizations_snapshot') }}
),

active_records as (
    select *
    from source_with_active_flag
    where dbt_valid_to is null
),

hard_deletes as (
    select *
    from source_with_active_flag
    where has_active_record = false
    qualify row_number() over (partition by organization_id order by dbt_valid_to desc) = 1
),

unioned_organizations as (
    select
        *,
        null as deleted_at
    from active_records

    union all

    select
        *,
        dbt_valid_to as deleted_at
    from hard_deletes

),

final as (
    select

    -- IDs
        organization_id,
        sf_account_id,

    -- Strings
        admin_link,
        organization_name,
        domain,
        financial_poc_full_name,
        financial_poc_email,
        churn_status,

    -- Numbers
        -- Misc
        org_age_in_months,
        churn_predicted_probability,
        average_ticket_sentiment,
        netx_days_until_payment_due,
        -- Contracts
        count_total_contracts_active,
        count_eor_contracts_active,
        count_milestone_contracts_active,
        count_fixed_contracts_active,
        count_payg_contracts_active,
        count_shielded_contracts_active,
        count_eor_terminations_requested_last30d,
        count_ic_terminations_requested_last30d,
        count_shield_terminations_requested_last30d,
        count_total_terminations_requested_last30d,
        count_total_six_month_created_contracts_active,
        count_payg_contracts_no_work,
        -- Revenues
        last_month_revenue,
        last_month_saas_revenue,
        latest_saas_revenue_3month_diff,
        latest_saas_revenue_3month_change,
        latest_saas_revenue_6month_diff,
        latest_saas_revenue_6month_change,
        last_month_non_saas_revenue,
        total_revenue,
        total_eor_revenue,
        total_contractor_revenue,
        total_saas_revenue,
        total_shield_revenue,
        total_other_revenue,
        mrr,
        eor_mrr,
        contractor_mrr,
        shield_mrr,
        other_mrr,
        total_arr,
        total_saas_arr,
        total_non_saas_arr,
        latest_saas_change,
        latest_total_rev_change,
        -- Invoices
        count_days_eor_outstanding,
        count_eor_outstanding_invoices,
        total_invoice_amount_usd_eor_outstanding_invoices,
        count_days_outstanding,
        count_outstanding_invoices,
        total_invoice_amount_usd_outstanding_invoices,
        count_days_pending,
        count_pending_invoices,
        usd_amount_pending_invoices,
        count_days_processing,
        count_processing_invoices,
        usd_amount_processing_invoices,

    -- Booleans
        has_early_invoice_processing,

    -- Dates
        first_payment_date,
        last_payment_date,
        last_saas_revenue_date,
        created_date,
        discount_ic_end_date,
        first_integration_date,
        last_churn_month,

    -- Timestamps
        min_eor_outstanding_start,
        min_outstanding_start,
        min_pending_start,
        min_processing_start,
        onboarding_check_list_completed_at,
        churn_predicted_at,
        greatest(coalesce(deleted_at, '1999-9-1'), dbt_valid_from) as updated_at,
        deleted_at

    from unioned_organizations
)

select *
from final
