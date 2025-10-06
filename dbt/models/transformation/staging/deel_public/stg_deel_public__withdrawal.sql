-- stg_deel_public__withdrawal.sql

{{
  config(
    materialized = 'table',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}


with transactions as (
    select
        id as transaction_id,
        user_id as profile_id
    from {{ source('deel_public_stream', 'transaction') }}
    where "_meta/op" != 'd'
),

final as (
    select
        -- IDs
        w.id as withdrawal_id,
        w.automation_rule_id,
        w.internal_tx_id as transaction_id,
        w.tx_id as external_transaction_id,
        w.withdrawal_method,
        w.client_method,
        t.profile_id,
        coalesce(
            w.payload['A/C'],
            w.payload['Account numbe'],
            w.payload['Account number'],
            w.payload['Account Number'],
            w.payload['account number'],
            w.payload['account_number'],
            w.payload['accountNumber'],
            w.payload['AccountNumber'],
            w.payload['accountNumberPhpAccountsOnly'],
            w.payload['accountNumberRib'],
            w.payload['bank account'],
            w.payload['bank account number'],
            w.payload['bank_account'],
            w.payload['bankAccount'],
            w.payload['bankaccountNumber'],
            w.payload['bankAccountNumber'],
            w.payload['bsb'],
            w.payload['BSB'],
            w.payload['bsbCode'],
            w.payload['clabe'],
            w.payload['Clabe'],
            w.payload['CLABE'],
            w.payload['CPF'],
            w.payload['cpfCnpj'],
            w.payload['Elektronisk IBAN-kontonummer'],
            w.payload['iban'],
            w.payload['Iban'],
            w.payload['IBAN'],
            w.payload['ibanAccountNumber'],
            w.payload['Norwegian account number'],
            w.payload['Numer IBAN BNP Paribas:'],
            w.payload['Papirformatert IBAN-kontonummer:'],
            w.payload['recipientsIban']
        )::text as account_number,
        w.payments_method_uuid,

        -- Strings
        w.status,
        w.reference,
        w.payment_method,
        w.used_psp,
        w.purpose,
        w.approval_required_reason,
        w.payload['type']::string as type,
        w.payload['address']['city']::string as city,
        w.payload['address']['state']::string as state,
        w.payload['address']['postCode']::string as post_code,
        coalesce(
            w.payload['address']['country'],
            w.payload['bankCountryCode']
        )::varchar as country,
        coalesce(w.payload['currency'], w.payload['withdrawalCurrency'])::varchar as currency,
        w.settlement_currency,
        coalesce(w.payload['name']::text, w.payload['accountHolderName']::text) as beneficiary_name,
        case
            when contains(w.payload['cardNumber']::text, '*') then 'masked_card_number'
            when w.payment_method = 'instant_card_transfer' and w.payload['cardNumber']::text like '4%' then 'VISA'
            when w.payment_method = 'instant_card_transfer' and w.payload['cardNumber']::text like '5%' then 'MC'
        end as ict_card_brand,

        -- Numerics
        try_to_number(w.settlement_amount::varchar) as settlement_amount,
        try_to_number(w.revenue::varchar) as revenue,

        -- Booleans
        w.skip_fees,

        -- Dates

        -- Timestamps
        w.paid_at::timestamp_tz as paid_at,
        w.created_at::timestamp_ntz as created_at,
        w.updated_at::timestamp_tz as updated_at,
        w._record_merged_at::timestamp_tz as _fivetran_synced,
        -- Semi-structured data
        w.payload,
        w.rates
    from {{ source('deel_public_stream', 'withdrawal') }} as w
        left join transactions as t
            on w.internal_tx_id = t.transaction_id
    where
        w."_meta/op" != 'd'
        and {{ filter_out_test_profile_id('t.profile_id') }}
)

select *
from final
