-- admin_panel_sales_crediting_partner_hub.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'deel_partner_hub',
    tags = ['daily']
) }}

select
    uid,
    account_id,
    organization_id::int::text as organization_id,
    account_name,
    primary_product_code,
    partner_account_id,
    partner_account_name,
    partner_relationship_name,
    type,
    pro_created_date,
    partner_commercial_model,
    partner_offer_amount,
    revenue_month,
    first_revenue_month,
    credited_mrr,
    revenue_type,
    partner_payout_amount
from {{ ref('rpt_sales_crediting_partners_hub') }}
