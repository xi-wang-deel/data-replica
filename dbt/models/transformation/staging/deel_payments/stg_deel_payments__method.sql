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
        coalesce(
            data['accountNumber'],
            data['recipientsAccountNumber'],
            data['Account number'],
            data['Account Number'],
            data['bankaccountNumber'],
            data['bankAccountNumber'],
            data['AccountNumber'],
            data['Account Number:'],
            data['bank_account_number'],
            data['bank_account']
        )::text as beneficiary_account_number,
        coalesce(
            data['bankName'],
            data['BankName'],
            data['bank_name'],
            data['Bank Name'],
            data['bankname'],
            data['Bank'],
            data['bank']
        )::text as beneficiary_bank_name,
        data['address']['country']::text as address_country,
        trim(upper(data['bic']))::text as bic,
        data['profileData']['country']::text as profile_data_country,
        data['profileData']['invoiceCountry']::text as profile_data_invoice_country,
        data['profileData']['taxResidence']::text as profile_data_tax_residence,
        -- Numerics
        funds_distribution,

        -- Booleans
        default_old as is_default, --noqa
        is_active_version,

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        archived_at::timestamp_tz as archived_at,
        NULL::timestamp_tz as deleted_at,
        flow_published_at::timestamp_tz as _fivetran_synced,

        -- Semi-structured data
        parse_json(data) as data,
    from {{ source('deel_payments_stream', 'method') }}
    where "_meta/op" != 'd'
)

select * from final
