-- gainsight_profiles

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'gainsight',
    tags = ['gainsight']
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
        email,
        domain,
        domain_type,
        country_code,

    -- Numbers
        count_days_eor_outstanding,
        count_eor_outstanding_invoices,
        total_invoice_amount_usd_eor_outstanding_invoices,
        count_days_outstanding,
        count_outstanding_invoices,
        total_invoice_amount_usd_outstanding_invoices,
        count_days_pending,
        count_pending_invoices,
        usd_amount_pending_invoices,
        count_days_processing,
        count_processing_invoices,
        usd_amount_processing_invoices,

    -- Timestamps
        created_at,
        last_paid_invoice,
        last_login,
        min_eor_outstanding_start,
        min_outstanding_start,
        min_pending_start,
        min_processing_start,
        greatest(coalesce(deleted_at, '1999-9-1'), dbt_valid_from) as updated_at,
        deleted_at

    from unioned_profiles
)

select *
from final
