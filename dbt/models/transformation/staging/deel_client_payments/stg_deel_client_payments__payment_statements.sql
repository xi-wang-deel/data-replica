-- stg_deel_client_payments__payment_statements

{{
  config(
    materialized = 'view',
    schema = 'deel_client_payments',
    tags = ['hourly']
  )
}}

-- THIS MODEL IS NOT TO BE USED FOR ANYTHING RELATED WITH INVOICES
-- data in this model is not yet ready to be used for invoicing purposes. However, we have been told
-- by engineering that it is needed to be used for payment ops, and stakeholders need a dashboard that uses this data
-- we're creating the model to use it for that, please don't use it for anything else
-- fintech team has identified issues with the table and it's considered unfinished

with source as (
    select
        * exclude (payment_method_fees, exchange_fees, payment_fees, user_rates, beneficiary_details, rates, fx_fees_params),
        parse_json(payment_method_fees::varchar) as payment_method_fees,
        parse_json(exchange_fees::varchar) as exchange_fees,
        parse_json(payment_fees::varchar) as payment_fees,
        parse_json(user_rates::varchar) as user_rates,
        parse_json(beneficiary_details::varchar) as beneficiary_details,
        parse_json(rates::varchar) as rates,
        parse_json(fx_fees_params::varchar) as fx_fees_params
    from {{ source('deel_client_payments_stream', 'payment_statements') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
),

final as (
    select
        -- Primary Key
        id as payment_statement_id,

        -- IDs
        team_id,
        organization_id,

        -- Strings
        payment_type,
        payment_currency,
        payment_method,
        reconciliation_status,
        status,

        -- Numerics
        actual_amount_paid,
        payment_processing_fee,
        null::number as allocated_amount,
        payment_amount_due,
        payment_amount,
        fee_credit_applied,
        amount,
        reconciled_amount,
        payment_balance_amount,
        deel_fee,
        exchange_fee,
        case
            when exchange_fees[payment_currency] = 'NaN' then null
            else round(exchange_fees[payment_currency]::float, 2)
        end as fx_exchange_fee_payment_currency,
        rates['rates'][payment_currency]::float as ps_payment_currency_rate,
        rates['risks'][payment_currency]::numeric(38, 8) as ps_fx_risks,
        rates['risk']::numeric(38, 8) as ps_fx_risk,

        -- Booleans

        -- Dates

        -- Timestamps
        _record_merged_at::timestamp_tz as _fivetran_synced,
        due_date,
        updated_at::timestamp_tz as updated_at,
        cancelled_at,
        money_received_at,
        mark_processing_at as processing_at,
        created_at::timestamp_tz as created_at,
        payment_approved_at,
        mark_paid_at as paid_at

        -- Semi-structured data

        -- Other

    from source
)

select *
from final
