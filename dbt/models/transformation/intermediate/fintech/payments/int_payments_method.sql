-- int_payments_method.sql

{{
  config(
    materialized = 'table',
    unique_key = 'payment_method_id',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with payments_method as (
    select
        pm.payment_method_id,
        pm.payment_method_uuid,
        pm.payment_method_chain_id,
        pm.status,
        pm.provider,
        case
            when pm.payment_method is not null then pm.payment_method
            when pm.iban is not null then 'bank_transfer'
            when pm.swift_bic is not null then 'bank_transfer'
            when pm.provider in ('BTS', 'DLOCAL', 'HSBC', 'JPMORGAN', 'MERCURY', 'WISE') then 'bank_transfer'
            when pm.provider = 'ALVIERE' then 'alviere'
            when pm.provider = 'PAYPAL' then 'pay_pal'
            else lower(pm.provider)
        end as payment_method,
        pm.client_ref,
        pm.provider_ref,
        pm.iban,
        pm.method_name,
        pm.client_type,
        pm.country_code,
        pm.address_country,
        pm.bic,
        pm.profile_data_country,
        pm.profile_data_invoice_country,
        pm.profile_data_tax_residence,
        pm.funds_distribution,
        pm.is_default,
        pm.is_active_version,
        pm.created_at,
        pm.updated_at,
        pm.archived_at,
        pm.deleted_at
    from {{ ref('stg_deel_payments__method') }} as pm
),

final as (
    select distinct
        -- IDs
        pm.payment_method_id,
        pm.payment_method_uuid,
        pm.payment_method_chain_id,

        -- Strings
        pm.status,
        pm.provider,
        pm.payment_method,
        pm.client_ref,
        pm.client_ref as profile_id,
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
    from payments_method as pm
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
        pm.payment_method,
        pm.client_ref,
        c.contractor_profile_id as profile_id,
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
    from payments_method as pm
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
        pm.payment_method,
        pm.client_ref,
        p.profile_id,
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
    from payments_method as pm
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
        pm.payment_method,
        pm.client_ref,
        null as profile_id,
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
    from payments_method as pm
    where pm.client_type in ('THIRD_PARTY_V1')
)

select *
from final
