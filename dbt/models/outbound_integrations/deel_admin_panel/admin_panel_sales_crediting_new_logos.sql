-- admin_panel_sales_crediting_new_logos.sql

{{ config(
    materialized = 'view',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'deel_admin_panel',
    tags = ['deel_admin_panel', 'daily']
) }}

select
    uid,
    source,
    original_record_uid,
    crediting_month,
    account_id,
    organization_id,
    company_name,
    opportunity_id,
    contract_ids,
    credit_date,
    contract_category,
    product,
    is_product_sor,
    credited_owner_id,
    credited_owner_name,
    credited_owner_email,
    last_payment,
    months_since_last_payment,
    last_credit_date,
    month_since_last_credit
from {{ ref('rpt_sales_crediting_new_logos') }}
