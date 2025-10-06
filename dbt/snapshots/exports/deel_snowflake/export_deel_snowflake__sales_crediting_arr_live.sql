{% snapshot export_deel_snowflake__sales_crediting_arr_live %}

{{
  config(
    tags = ['hourly'],
    target_schema = 'export_deel_snowflake',
    unique_key = 'uid',
    strategy = 'check',
    check_cols = 'all',
    invalidate_hard_deletes = true
  )
}}

    select
    -- IDs
        uid,
        crediting_owner_id,
        organization_id,
        contract_id,
        core_credit_id,

        -- STRINGs
        company_name,
        contract_category,
        crediting_value_rule,
        revenue_stream_id,
        revenue_stream_name,
        crediting_owner_type,
        crediting_owner_name,
        crediting_owner_email,
        crediting_owner_manager,
        crediting_role,
        crediting_owner_job_title,
        crediting_status,

        -- NUMERICS
        crediting_mrr,
        crediting_arr,

        -- BOOLEANs
        is_admin_synced,
        is_credited,
        is_primary_territory,

        -- DATEs
        crediting_date,
        crediting_month,
        crediting_window_start,
        crediting_window_end
    from {{ ref('int_sales_crediting_arr_pre_audit') }}
    where crediting_date >= '2024-12-01' -- making sure we're not capturing all historical data that's not needed
    and crediting_date >= date_trunc('month', current_date) - interval '1 month'

{% endsnapshot %}
