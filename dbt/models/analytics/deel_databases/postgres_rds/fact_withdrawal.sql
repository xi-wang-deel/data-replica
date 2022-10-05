{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["hourly", "transform"]
) }}

with conversion as (
    select
        fxt.conversion_date::date as conversion_date,
        fxt.to_currency,
        avg(fxt.rate) as rate
    from {{ ref('forex') }} fxt
    group by 1, 2
)

select
    w.withdrawal_id,
    w.automation_rule_id,
    w.transaction_id,
    w.external_transaction_id,
    t.profile_id as withdrawer_profile_id,
    w.status,
    w.reference,
    w.payment_method,
    w.payload['type']::string as type,
    w.payload,
    w.payload['address']['city']::string as city,
    w.payload['address']['state']::string as state,
    w.payload['address']['postCode']::string as post_code,
    w.payload['address']['country']::varchar as country,
    ifnull(w.payload['currency'], w.payload['withdrawalCurrency'])::varchar as currency,
    iff(t.currency in ('USD', 'USDC'), 1, ifnull(w.rates['rates'][t.currency], c.rate))::numeric(38, 8) as conversion_rate,
    w.rates,
    w.withdrawal_method,
    w.settlement_amount,
    w.paid_at,
    w.revenue,
    w.used_psp,
    w.settlement_currency,
    w.purpose,
    w.approval_required_reason,
    w.client_method,
    w.created_at,
    case
        when datediff('day',w.created_at,current_date()) > 30 then ' 30 days +'
        else to_char(w.created_at,'yyyy-mm-dd')
    end as created_date_category, --Column for back-office cleanliness dashboard
    w.updated_at,
    t.currency as transaction_currency,
    iff((w.used_psp = 'coinbase' or w.payment_method = 'coinbase'), coalesce(w.payload['currency'], w.payload['withdrawalCurrency'])::string, t.currency) as transaction_currency_with_crypto,
    (t.amount * -1) as transaction_amount,
    round(abs(t.amount / conversion_rate), 2) as withdrawal_amount_usd,
    coalesce(
        w.payload['A/C']::text,
        w.payload['Account numbe']::text,
        w.payload['Account number']::text,
        w.payload['Account Number']::text,
        w.payload['account number']::text,
        w.payload['account_number']::text,
        w.payload['accountNumber']::text,
        w.payload['AccountNumber']::text,
        w.payload['accountNumberPhpAccountsOnly']::text,
        w.payload['accountNumberRib']::text,
        w.payload['bank account']::text,
        w.payload['bank account number']::text,
        w.payload['bank_account']::text,
        w.payload['bankAccount']::text,
        w.payload['bankaccountNumber']::text,
        w.payload['bankAccountNumber']::text,
        w.payload['bsb']::text,
        w.payload['BSB']::text,
        w.payload['bsbCode']::text,
        w.payload['clabe']::text,
        w.payload['Clabe']::text,
        w.payload['CLABE']::text,
        w.payload['CPF']::text,
        w.payload['cpfCnpj']::text,
        w.payload['Elektronisk IBAN-kontonummer']::text,
        w.payload['iban']::text,
        w.payload['Iban']::text,
        w.payload['IBAN']::text,
        w.payload['ibanAccountNumber']::text,
        w.payload['Norwegian account number']::text,
        w.payload['Numer IBAN BNP Paribas:']::text,
        w.payload['Papirformatert IBAN-kontonummer:']::text,
        w.payload['recipientsIban']::text) as account_number
from 
    {{ active_snapshot('withdrawal_snapshot') }} as w
    left join {{ active_snapshot('transactions_snapshot') }} as t
        on t.transaction_id = w.transaction_id
    left join conversion as c
        on t.currency = c.to_currency
        and t.created_at::date = c.conversion_date
where
    {{ filter_out_test_profile_id('t.profile_id') }} -- TODO: this should be only in one place before/after snapshot