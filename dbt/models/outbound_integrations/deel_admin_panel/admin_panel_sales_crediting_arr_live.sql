-- admin_panel_sales_crediting_arr_live.sql

{{ config(
    materialized = 'view',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'deel_admin_panel',
    tags = ['deel_admin_panel', 'daily']
) }}


select
    uid,
    crediting_date,
    crediting_month,
    company_name,
    crediting_owner_id,
    organization_id,
    contract_id,
    contract_category,
    crediting_value_rule,
    revenue_stream_id,
    crediting_window_start,
    crediting_window_end,
    crediting_mrr,
    crediting_arr,
    crediting_owner_name,
    crediting_owner_email,
    crediting_owner_manager,
    crediting_role,
    crediting_owner_job_title,
    crediting_status,
    is_primary_territory,
    is_admin_synced,
    is_credited,
    dbt_valid_from as updated_at
from {{ ref('export_deel_snowflake__sales_crediting_arr_live_snapshot') }}
where dbt_valid_to is null
