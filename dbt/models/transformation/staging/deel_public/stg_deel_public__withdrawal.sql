-- stg_deel_public__withdrawal.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}


with final as (
    select
        -- IDs
        id as withdrawal_id,
        automation_rule_id,
        internal_tx_id as transaction_id,
        tx_id as external_transaction_id,
        withdrawal_method,
        client_method,
        coalesce(
            payload['A/C'],
            payload['Account numbe'],
            payload['Account number'],
            payload['Account Number'],
            payload['account number'],
            payload['account_number'],
            payload['accountNumber'],
            payload['AccountNumber'],
            payload['accountNumberPhpAccountsOnly'],
            payload['accountNumberRib'],
            payload['bank account'],
            payload['bank account number'],
            payload['bank_account'],
            payload['bankAccount'],
            payload['bankaccountNumber'],
            payload['bankAccountNumber'],
            payload['bsb'],
            payload['BSB'],
            payload['bsbCode'],
            payload['clabe'],
            payload['Clabe'],
            payload['CLABE'],
            payload['CPF'],
            payload['cpfCnpj'],
            payload['Elektronisk IBAN-kontonummer'],
            payload['iban'],
            payload['Iban'],
            payload['IBAN'],
            payload['ibanAccountNumber'],
            payload['Norwegian account number'],
            payload['Numer IBAN BNP Paribas:'],
            payload['Papirformatert IBAN-kontonummer:'],
            payload['recipientsIban']
        )::text as account_number,
        payments_method_uuid,

        -- Strings
        status,
        reference,
        payment_method,
        used_psp,
        purpose,
        approval_required_reason,
        payload['type']::string as type,
        payload['address']['city']::string as city,
        payload['address']['state']::string as state,
        payload['address']['postCode']::string as post_code,
        coalesce(
            payload['address']['country'],
            payload['bankCountryCode']
        )::varchar as country,
        coalesce(payload['currency'], payload['withdrawalCurrency'])::varchar as currency,
        settlement_currency,
        coalesce(payload['name']::text, payload['accountHolderName']::text) as beneficiary_name,
        case
            when contains(payload['cardNumber']::text, '*') then 'masked_card_number'
            when payment_method = 'instant_card_transfer' and payload['cardNumber']::text like '4%' then 'VISA'
            when payment_method = 'instant_card_transfer' and payload['cardNumber']::text like '5%' then 'MC'
        end as ict_card_brand,

        -- Numerics
        settlement_amount,
        revenue,

        -- Booleans
        skip_fees,

        -- Dates

        -- Timestamps
        paid_at,
        created_at,
        updated_at,
        _fivetran_synced,
        -- Semi-structured data
        payload,
        rates
    from {{ source('deel_public', 'withdrawal') }}
    where _fivetran_deleted = false
)

select *
from final
