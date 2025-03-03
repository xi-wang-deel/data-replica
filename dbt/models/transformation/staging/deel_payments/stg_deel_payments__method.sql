-- stg_deel_payments__method

{{
  config(
    materialized = 'view',
    schema = 'deel_payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as payment_method_id,
        uuid as payment_method_uuid,
        method_chain_id as payment_method_chain_id,

        -- Strings
        status,
        provider,
        client_ref,
        provider_ref,
        method_name,
        client_type,
        trim(data['selectedMethod'], '"') as payment_method,
        trim(data['originalName'], '"') as original_name,
        trim(data['fullName']::string, '"') as full_name,
        trim(data['addressLine1'], '"') as address_line_1,
        trim(data['addressLine2'], '"') as address_line_2,
        trim(data['city'], '"') as city,
        trim(data['postal'], '"') as postal_code,
        trim(data['provinceState'], '"') as province_state,
        trim(data['countryCode'], '"') as country_code,
        trim(data['bankName']::string, '"') as bank_name,
        trim(data['bankCountryCode']::string, '"') as bank_country_code,
        trim(data['currency']::string, '"') as currency,
        trim(data['iban']::string, '"') as iban,
        trim(coalesce(data['swiftBic'], data['bic'])::string, '"') as swift_bic,

        -- Numerics
        funds_distribution,

        -- Booleans
        "DEFAULT"::boolean as is_default,
        is_active_version,

        -- Dates

        -- Timestamps
        created_at,
        updated_at,
        archived_at,
        deleted_at,
        _fivetran_synced,

        -- Semi-structured data
        data
    from {{ source('deel_payments', 'method') }}
    where _fivetran_deleted = false
)

select * from final
