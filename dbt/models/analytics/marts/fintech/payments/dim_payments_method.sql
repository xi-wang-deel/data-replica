-- dim_payments_method.sql

{{
  config(
    materialized = 'table',
    unique_key = 'payment_method_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payments',
    tags = ['hourly']
  )
}}

with auto_withdraw as (
    select distinct
        profile_id,
        is_auto_withdraw_enabled
    from {{ ref('stg_deel_public__profile') }}
),

final as (
    select
        -- IDs
        pm.payment_method_id,
        pm.payment_method_uuid,
        pm.payment_method_chain_id,

        -- Strings
        pm.status,
        pm.provider,
        pm.payment_method,
        pm.client_ref,
        pm.profile_id,
        pm.provider_ref,
        pm.method_name,
        pm.client_type,
        pm.country_code,
        pm.address_country,
        pm.bic,
        pm.profile_data_country,
        pm.profile_data_invoice_country,
        pm.profile_data_tax_residence,

        -- Numerics
        pm.funds_distribution,
        count(distinct iff(pm.archived_at is null and pm.is_active_version = true, pm.payment_method_chain_id, null))
            over (partition by pm.profile_id)
            as active_methods_count,

        -- Booleans
        pm.is_default,
        pm.is_active_version,
        coalesce(pm.funds_distribution > 0 and aw.is_auto_withdraw_enabled, false) as is_auto_withdraw_enabled,
        active_methods_count > 1 as has_more_than_one_active_method,

        -- Dates

        -- Timestamps
        pm.created_at,
        pm.updated_at,
        pm.archived_at,
        pm.deleted_at

        -- Semi-structured data
    from {{ ref('int_payments_method') }} as pm
        left join auto_withdraw as aw
            on pm.profile_id = aw.profile_id
)

select *
from final
