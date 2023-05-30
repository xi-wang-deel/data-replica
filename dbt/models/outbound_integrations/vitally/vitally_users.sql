-- vitally_users

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'vitally',
    tags = ['hourly', 'vitally']
) }}

-- Description:
-- This is the outbound users table that populates the data in Vitally.
-- This pulls from the snapshot table to only include active records.

select
    profile_id,
    last_sf_contact_id,
    user_type,
    vitally_accounts_id,
    account_name,
    created_at,
    email,
    domain,
    domain_type,
    name,
    country_code,
    last_saas_revenue_date,
    last_paid_invoice,
    status,
    last_login,
    csm_rating,
    obm_rating,
    oboarding_rating,
    team_rating,
    platform_rating,
    last_csm_csat_submitted_at,
    last_obm_csat_submitted_at,
    last_scale_csat_submitted_at,
    count_total_contracts_active,
    count_eor_contracts_active,
    count_milestone_contracts_active,
    count_fixed_contracts_active,
    count_payg_contracts_active,
    count_shielded_contracts_active,
    count_new_contracts,
    count_waiting_for_client_sign_contracts,
    count_waiting_for_contractor_sign_contracts,
    count_waiting_for_employee_sign_contracts,
    min_eor_outstanding_start,
    count_days_eor_outstanding,
    count_eor_outstanding_invoices,
    total_invoice_amount_usd_eor_outstanding_invoices,
    min_outstanding_start,
    count_days_outstanding,
    count_outstanding_invoices,
    total_invoice_amount_usd_outstanding_invoices,
    min_pending_start,
    count_days_pending,
    count_pending_invoices,
    usd_amount_pending_invoices,
    min_processing_start,
    count_days_processing,
    count_processing_invoices,
    usd_amount_processing_invoices,
    mrr,
    eor_mrr,
    contractor_mrr,
    shield_mrr,
    other_mrr,
    total_revenue,
    total_eor_revenue,
    total_contractor_revenue,
    total_shield_revenue,
    total_other_revenue,
    dbt_updated_at as updated_at
from
    {{ ref('vitally_users_history') }}
where dbt_valid_to is null
    and is_active = true
    and deleted_at is null
    and vitally_accounts_id is not null
