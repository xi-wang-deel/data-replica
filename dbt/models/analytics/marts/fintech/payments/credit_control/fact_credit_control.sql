-- fact_credit_control.sql

{{
  config(
    materialized = 'table',
    unique_key = 'primary_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_credit_control',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        primary_key,
        invoice_id,
        organization_id,
        shield_agreement_datum_id,

        -- Strings
        invoice_status,
        product_category,
        invoice_category,
        contract_type,
        invoice_type,
        organization_name,
        screening_status,
        admin_org_link,
        csm,
        netx_type,
        admin_invoice_dash_link,
        payment_method_type_group,
        collection_stages,
        collection_actions,
        overdue_days_bucket,

        -- Numerics
        current_overdue_days_cnt,
        overdue_days_cnt,
        amount_usd,
        credit_score_probability,

        -- Booleans
        is_contractor_payout_blocked,
        is_deposit_refund_blocked,
        is_week_last_day_or_now,
        is_month_last_day_or_now,
        is_quarter_last_day_or_now,
        is_year_last_day_or_now,
        is_current_state,
        has_entities_w_gp_early_payouts_allowed,
        has_entities_w_gp_notifications_enabled,
        has_entities_w_eor_early_payouts_allowed,
        has_entities_w_eor_notifications_enabled,
        has_blocked_withdrawals_from_balance,
        is_written_off,

        -- Dates
        date,
        paid_or_current_date,
        modified_due_date,

        -- Timestamps
        issued_at

        -- Semi-structured data
    from {{ ref('int_credit_control') }}
)

select * from final
