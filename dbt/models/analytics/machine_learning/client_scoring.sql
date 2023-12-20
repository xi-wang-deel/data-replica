-- client_scoring.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'machine_learning',
    tags = ['temp_monthly']
) }}

select
    p.organization_id,
    o.legal_company_name_clean as organization_name,
    p.month::date as month,
    coalesce(p.prediction = 1, false) as prediction,
    p.probability,
    p.saved_at,
    f.org_size_segment,
    f.org_industry,
    f.billing_country_code,
    f.total_entities,
    f.month_tenure,
    f.total_paid_invoices,
    f.invoice_paid_3_months,
    f.invoices_paid_6_months,
    f.invoices_paid_12_months,
    f.total_saas_rev_usd_3_months,
    f.total_saas_rev_usd_6_months,
    f.total_saas_rev_usd_12_months,
    f.total_contracts,
    f.total_teams,
    f.total_profiles,
    f.avg_days_to_pay_invoice,
    f.median_days_to_pay_invoice,
    f.total_overdue_invoices,
    f.total_overdue_invoices_share,
    f.avg_days_overdue_invoice,
    f.median_days_overdue_invoice,
    f.total_not_paid_invoices,
    f.total_not_paid_invoices_share,
    f.invoices_issued_3_months,
    f.invoices_issued_6_months,
    f.invoices_issued_12_months,
    f.invoices_overdue_3_months,
    f.invoices_overdue_6_months,
    f.invoices_overdue_12_months,
    f.invoices_not_paid_3_months,
    f.invoices_not_paid_6_months,
    f.invoices_not_paid_12_months,
    f.invoices_overdue_3_months_share,
    f.invoices_overdue_6_months_share,
    f.invoices_overdue_12_months_share,
    f.invoices_not_paid_3_months_share,
    f.invoices_not_paid_6_months_share,
    f.invoices_not_paid_12_months_share,
    coalesce(f.target_not_paid_invoices_3_month > 0, false) as target_not_paid_invoices_3_month
from
    {{ ref('stg_machine_learning_deel__client_scoring_predictions') }} as p
    inner join {{ ref('deposit_scoring_existing_orgs') }} as f
        on
            p.organization_id = f.organization_id
            and p.month = f.analysed_month
    inner join {{ ref('dim_organization') }} as o
        on p.organization_id = o.organization_id
