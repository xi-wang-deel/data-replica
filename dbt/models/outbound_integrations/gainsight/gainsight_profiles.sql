-- gainsight_profiles

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'gainsight',
    tags = ['gainsight'],
    persist_docs = {'relation': true, 'columns': true}
) }}


with source_with_active_flag as (
    select
        *,
        boolor_agg(dbt_valid_to is null) over (partition by profile_key) as has_active_record
    from {{ ref('export__gainsight_profiles_snapshot') }}
),

active_records as (
    select *
    from source_with_active_flag
    where dbt_valid_to is null
),

hard_deletes as (
    select *
    from source_with_active_flag
    where has_active_record = false
    qualify row_number() over (partition by profile_key order by dbt_valid_to desc) = 1
),

unioned_profiles as (
    select
        *,
        null as deleted_at
    from active_records

    union all

    select
        *,
        dbt_valid_to as deleted_at
    from hard_deletes

),

final as (
    select

    -- IDs
        profile_id,
        organization_id,
        last_sf_contact_id,
        profile_key,

    -- Strings
        profile_type,
        organization_name,
        first_name,
        last_name,
        email,
        domain,
        domain_type,
        country_code,

    -- Numbers
        count_days_eor_outstanding,
        count_invoices_eor_outstanding,
        total_amount_usd_invoices_eor_outstanding,
        count_days_outstanding,
        count_invoices_outstanding,
        total_amount_usd_invoices_outstanding,
        count_days_pending,
        count_invoices_pending,
        total_amount_usd_invoices_pending,
        count_days_processing,
        count_invoices_processing,
        total_amount_usd_invoices_processing,

    -- Timestamps
        min_invoice_eor_outstanding_at,
        min_invoice_outstanding_at,
        min_invoice_pending_at,
        min_invoice_processing_at,
        created_at,
        max_invoice_paid_at,
        max_login_at,

        greatest(coalesce(deleted_at, '1999-9-1'), dbt_valid_from) as updated_at,
        deleted_at

    from unioned_profiles
)

select *
from final
