
{% snapshot export_deel_snowflake__sales_crediting_bookings_live_snapshot %}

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
    original_credited_owner_id as crediting_owner_id,
    organization_id,
    opportunity_id,

    -- STRINGs
    company_name,
    quote_number,
    quote_status,
    prepaid_contract_ids,
    crediting_owner_type,
    quote_payment_frequency,
    quote_agreement_term,
    product_name_sfdc,
    product_category_comp,
    product_credit_type,
    credited_owner_name,
    credited_owner_email,

    -- NUMERICS
    year_1,
    year_2,
    year_3,
    year_4,
    year_5,
    total_commitment_usd,
    incremental_commitment_usd,

    -- BOOLEANs
    is_credited,
    is_superseding,
    is_product_credit_eligible,
    is_signed,
    is_closed_won,
    is_synced,
    is_payment_initiated,
    has_valid_contract,
    is_product_sor,

    -- DATEs
    credit_at,
    crediting_month,
    closed_won_date,
    signed_date,
    first_contract_created_date,
    first_payment_date
  
   from {{ ref('rpt_sales_crediting_bookings_original') }}

{% endsnapshot %}
