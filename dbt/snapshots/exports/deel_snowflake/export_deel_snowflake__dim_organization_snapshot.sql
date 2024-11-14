{% snapshot export_deel_snowflake__dim_organization_snapshot %}

{{
  config(
    tags = ['daily'],
    target_schema = 'export_deel_snowflake',
    unique_key = 'organization_id',
    strategy = 'check',
    check_cols = ['check_key'],
    invalidate_hard_deletes = true
  )
}}

-- Defines the columns used in Syncari integration, check only them to avoid spamming the system
{% set check_cols = [
  'account_id', 'name', 'type', 'account_type', 'billing_country_code', 'industry',
  'legal_company_name_clean', 'legal_entity_city', 'legal_entity_province',
  'legal_entity_country_code', 'eor_contracts_count', 'noneor_contracts_count',
  'org_age_in_months', 'is_churn', 'crediting_window_start', 'crediting_window_end','crediting_window_end_original', 'first_payment_date',
  'last_payment_date', 'first_payment_date_including_deposits',
  'last_payment_date_including_deposits', 'first_prepaid_invoice_payment_date',
  'last_prepaid_invoice_payment_date', 'pts_target_first_payment_date',
  'onboarding_completed_at'
] %}

    select
        {# {{ dbt_utils.star(ref('dim_organization')) }} #}
        -- Select only required columns and cast as their required types for Syncari integration

        -- IDs
        {{ dbt_utils.generate_surrogate_key(check_cols) }} as check_key,
        organization_id::int as organization_id,
        account_id::string as account_id,

        -- STRINGs
        name::string as name,
        type::string as type,
        account_type::string as account_type,
        billing_country_code::string as billing_country_code,
        industry::string as industry,
        legal_company_name_clean::string as legal_company_name_clean,
        legal_entity_city::string as legal_entity_city,
        legal_entity_province::string as legal_entity_province,
        legal_entity_country_code::string as legal_entity_country_code,

        -- NUMBERs
        eor_contracts_count::int as eor_contracts_count,
        noneor_contracts_count::int as noneor_contracts_count,
        org_age_in_months::int as org_age_in_months,

        -- BOOLEANs
        is_churn::boolean as is_churn,

        -- DATEs
        crediting_window_start::date as crediting_window_start,
        crediting_window_end::date as crediting_window_end,
        crediting_window_end_original::date as crediting_window_end_original,
        first_payment_date::date as first_payment_date,
        last_payment_date::date as last_payment_date,
        first_payment_date_including_deposits::date as first_payment_date_including_deposits,
        last_payment_date_including_deposits::date as last_payment_date_including_deposits,
        first_prepaid_invoice_payment_date::date as first_prepaid_invoice_payment_date,
        last_prepaid_invoice_payment_date::date as last_prepaid_invoice_payment_date,

        -- TIMESTAMPs
        pts_target_first_payment_date::timestamp as pts_target_first_payment_date,
        onboarding_completed_at::timestamp as onboarding_check_list_completed_at

    from {{ ref('dim_organization') }}

{% endsnapshot %}
