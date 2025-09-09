-- admin_panel_sales_crediting_arr_live.sql

{{ config(
    materialized = 'view',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'deel_admin_panel',
    tags = ['deel_admin_panel', 'hourly']
) }}


with final as (
    select
        uid,
        crediting_date,
        crediting_month,
        company_name,
        crediting_owner_type,
        crediting_owner_id,
        core_credit_id,
        organization_id,
        contract_id,
        contract_category,
        crediting_value_rule,
        revenue_stream_id,
        revenue_stream_name,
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
        updated_at,
        is_deleted_uid
    from {{ ref('int_sales_crediting_arr_live_outbound') }}
    where is_included_in_outbound and is_mass_change = false
)

select * from final
