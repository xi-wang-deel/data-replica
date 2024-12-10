-- admin_panel_sales_crediting_arr.sql

{{ config(
    materialized = 'view',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'deel_admin_panel',
    tags = ['deel_admin_panel', 'daily']
) }}

select
    id,
    uid,
    crediting_date as credit_at, -- renaming intentional to avoid redundant work for backend devs. This model will be deprecated
    crediting_month,
    account_id,
    company_name,
    crediting_owner_id as credited_owner_id,
    organization_id,
    contract_id,
    contract_category,
    crediting_value_rule,
    revenue_stream_id,
    crediting_window_start,
    crediting_window_end,
    crediting_mrr as credited_mrr,
    crediting_arr as credited_arr,
    segment,
    region,
    sub_region,
    crediting_owner_name as credited_owner_name,
    crediting_owner_email as credited_owner_email,
    crediting_owner_manager as credited_owner_manager,
    crediting_role,
    crediting_owner_job_title as credited_owner_job_title,
    crediting_status as credit_status,
    is_primary_territory,
    snapshot_date,
    is_live,
    is_admin_synced,
    is_audit_override,
    audit_file_row,
    is_credit_status_due,
    is_credited
from {{ ref('int_sales_crediting_arr') }}
