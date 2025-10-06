{% snapshot export_deel_snowflake__sales_crediting_bookings_live %}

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
        crediting_owner_name,
        crediting_owner_email,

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
        crediting_date,
        crediting_month,
        closed_won_date,
        signed_date,
        first_contract_created_date,
        first_payment_date
    from {{ ref('int_sales_crediting_bookings_pre_audit') }}

{% endsnapshot %}
