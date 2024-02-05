-- int_payments_method.sql

{{
  config(
    materialized = 'table',
    unique_key = 'payment_method_id',
    schema = 'payments',
    tags = ['hourly']
  )
}}

with final as (
    select distinct
        -- IDs
        pm.payment_method_id,
        pm.payment_method_uuid,
        pm.payment_method_chain_id,

        -- Strings
        pm.status,
        pm.provider,
        pm.client_ref,
        pm.client_ref as profile_id,
        pm.provider_ref,
        pm.method_name,
        pm.client_type,
        pm.country_code,

        -- Numerics
        pm.funds_distribution,

        -- Booleans
        pm.is_default,
        pm.is_active_version,

        -- Dates

        -- Timestamps
        pm.created_at,
        pm.updated_at,
        pm.archived_at,
        pm.deleted_at

        -- Semi-structured data
    from {{ ref('stg_deel_payments__method') }} as pm
    where pm.client_type in ('CONTRACTOR_V1', 'CLIENT_V1', 'EOR_V1', 'PEO_V1', 'TREASURY_V1')

    union all

    select distinct
        -- IDs
        pm.payment_method_id,
        pm.payment_method_uuid,
        pm.payment_method_chain_id,

        -- Strings
        pm.status,
        pm.provider,
        pm.client_ref,
        p.profile_id,
        pm.provider_ref,
        pm.method_name,
        pm.client_type,
        pm.country_code,

        -- Numerics
        pm.funds_distribution,

        -- Booleans
        pm.is_default,
        pm.is_active_version,
        -- Dates

        -- Timestamps
        pm.created_at,
        pm.updated_at,
        pm.archived_at,
        pm.deleted_at

        -- Semi-structured data
    from {{ ref('stg_deel_payments__method') }} as pm
        left join {{ ref('stg_deel_employment__employees') }} as e
            on pm.client_ref = e.employee_id
        left join {{ ref('stg_deel_public__profile') }} as p
            on e.profile_id = p.profile_id
    where pm.client_type in ('GP_V1')

    union all

    select distinct
        -- IDs
        pm.payment_method_id,
        pm.payment_method_uuid,
        pm.payment_method_chain_id,

        -- Strings
        pm.status,
        pm.provider,
        pm.client_ref,
        c.contractor_profile_id as profile_id,
        pm.provider_ref,
        pm.method_name,
        pm.client_type,
        pm.country_code,

        -- Numerics
        pm.funds_distribution,

        -- Booleans
        pm.is_default,
        pm.is_active_version,
        -- Dates

        -- Timestamps
        pm.created_at,
        pm.updated_at,
        pm.archived_at,
        pm.deleted_at

        -- Semi-structured data
    from {{ ref('stg_deel_payments__method') }} as pm
        left join {{ ref('stg_deel_public__contract') }} as c
            on pm.client_ref = c.contract_oid
    where pm.client_type in ('GP_V2')

    union all

    select distinct
        -- IDs
        pm.payment_method_id,
        pm.payment_method_uuid,
        pm.payment_method_chain_id,

        -- Strings
        pm.status,
        pm.provider,
        pm.client_ref,
        p.profile_id,
        pm.provider_ref,
        pm.method_name,
        pm.client_type,
        pm.country_code,

        -- Numerics
        pm.funds_distribution,

        -- Booleans
        pm.is_default,
        pm.is_active_version,
        -- Dates

        -- Timestamps
        pm.created_at,
        pm.updated_at,
        pm.archived_at,
        pm.deleted_at

        -- Semi-structured data
    from {{ ref('stg_deel_payments__method') }} as pm
        left join {{ ref('stg_deel_public__hris_profiles') }} as hp
            on pm.client_ref = hp.hris_profile_id
        left join {{ ref('stg_deel_public__profile') }} as p
            on pm.client_ref = p.profile_id
    where pm.client_type in ('HRIS_V1')

    union all

    select distinct
        -- IDs
        pm.payment_method_id,
        pm.payment_method_uuid,
        pm.payment_method_chain_id,

        -- Strings
        pm.status,
        pm.provider,
        pm.client_ref,
        null as profile_id,
        pm.provider_ref,
        pm.method_name,
        pm.client_type,
        pm.country_code,

        -- Numerics
        pm.funds_distribution,

        -- Booleans
        pm.is_default,
        pm.is_active_version,

        -- Dates

        -- Timestamps
        pm.created_at,
        pm.updated_at,
        pm.archived_at,
        pm.deleted_at

        -- Semi-structured data
    from {{ ref('stg_deel_payments__method') }} as pm
    where pm.client_type in ('THIRD_PARTY_V1')
)

select *
from final
