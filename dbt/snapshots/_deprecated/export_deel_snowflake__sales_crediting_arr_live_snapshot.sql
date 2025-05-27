{% snapshot export_deel_snowflake__sales_crediting_arr_live_snapshot %}

{{
  config(
    tags = [],
    target_schema = 'export_deel_snowflake',
    unique_key = 'uid',
    strategy = 'check',
    check_cols = 'all',
    invalidate_hard_deletes = true,
    enabled = false
  )
}}

    select
    -- IDs
        uid,
        crediting_owner_id,
        organization_id,
        try_cast(contract_id as integer) as contract_id, --needed to keep the datatype the same

        -- STRINGs
        company_name,
        contract_category,
        crediting_value_rule,
        revenue_stream_id,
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
{% endsnapshot %}
 