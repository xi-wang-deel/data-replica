
{% snapshot export_deel_snowflake__organization_existing_products_snapshot %}

{{
  config(
    tags = ['daily'],
    target_schema = 'export_deel_snowflake',
    unique_key = 'unique_key',
    strategy = 'check',
    check_cols = 'all',
    invalidate_hard_deletes = true,
    enabled = false
  )
}}

select
    -- IDs
    {{ dbt_utils.generate_surrogate_key(['organization_id', 'product_category_comp', 'product_code']) }} as unique_key,
    organization_id::int as organization_id,
    account_id::string as account_id,
    product_name_id::string as product_name_id,

    -- STRINGs
    product_category_comp::string as product_category_comp,
    product_code::string as product_code,

    -- BOOLEANs
    is_existing_product::boolean as is_existing_product,

    -- DATEs
    last_paid_date::date as last_paid_date
  
   from {{ ref('int_organization_existing_products_monthly') }}
   where interval_month = date_trunc('month', current_date)

{% endsnapshot %}
