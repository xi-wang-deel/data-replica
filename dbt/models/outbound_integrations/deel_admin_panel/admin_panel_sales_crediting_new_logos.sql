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
    to_varchar(crediting_month, 'YYYY-mm') as crediting_month,
    organization_id,
    company_name,
    opportunity_id,
    contract_ids,
    crediting_date as credit_date,
    contract_category,
    product,
    is_product_sor,
    crediting_owner_id as credited_owner_id,
    crediting_owner_name as credited_owner_name,
    crediting_owner_email as credited_owner_email,
    last_payment,
    months_since_last_payment,
    last_crediting_date as last_credit_date,
    month_since_last_credit
from {{ ref('int_sales_crediting_new_logos_live_outbound') }}
