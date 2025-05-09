-- peo_packages_funding

{{
  config(
    materialized = 'view',
    unique_key = 'payout_package_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        payment_package_id,
        payment_package_oid,
        invoice_id,
        organization_id,
        legal_entity_id,

        -- Strings
        company_name,
        legal_entity_name,
        payment_package_name,
        payment_package_status,
        csm,
        payout_type,
        payroll_currency,
        payment_status,
        invoice_admin_dash_link,
        invoice_status,
        payment_method_type,
        payment_method,
        invoice_currency,

        -- Numerics
        payroll_amount_wo_liabilities,
        invoice_amount,
        -- Booleans
        is_blocked_by_credit_control,

        -- Dates

        payment_package_created_date,
        payment_package_due_date,
        payroll_cycle_start,
        payroll_cycle_end,
        invoice_due_date,
        invoice_paid_at,
        invoice_money_received_at,

        -- Timestamps

        -- Semi-structured data
        credit_control_tags_list
    from {{ ref('int_peo_packages_funding') }}
)

select *
from final
