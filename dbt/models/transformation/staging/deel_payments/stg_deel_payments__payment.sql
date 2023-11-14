-- stg_deel_payments__payment

{{
  config(
    materialized = 'table',
    schema = 'deel_payments',
    tags = ['hourly']
  )
}}
with temp_removal as (
    select *
    from {{ source('deel_payments', 'payment') }}
    where
        id not in (3713733, 3908568) -- causing an issue on 10/9 and 11/8 after column converted to varchar -- todo: revisit why change occurred and alter downstream models
),

final as (
    select
        -- IDs
        id as payment_id,
        client_ref::int as transaction_id,
        provider_ref,
        coalesce(data['method']['data']['bic'], data['bic'])::varchar as beneficiary_swift,
        data['method']['data']['intermediary']['bic']::varchar as intermediary_swift,
        method_id,
        method_uuid,
        paysend_global_id,
        jpm_ach_trace_id,

        -- Strings
        status,
        provider,
        currency,
        fees:currency::text as to_currency,
        fees:exchangeRate::float as fx_rate_currency,
        settlement_currency,
        data['method']['data']['currency']:varchar as bank_data_currency,
        data['address']['country']::varchar as country,
        coalesce(
            data['method']['data']['legalType'],
            data['method']['data']['details']['legalType'],
            data['method']['data']['bank']['legalType'],
            data['legalType'],
            data['data']['legalType']
        )::text as legal_type,
        data['method']['data']['account_type']::varchar as account_type,
        data['method']['data']['type']::varchar as payment_type,
        coalesce(data['method']['data']['aba'], data['aba'])::varchar as payment_method_aba,
        uetr,

        -- Numerics
        amount,
        settlement_amount,
        fees['exchangeFixed']::float as fees_exchange_fixed,
        fees['exchangeVariable']::float as fees_exchange_variable,
        fees['exchangeTotal']::float as fees_exchange_total,
        fees['fxSpread']::float as fees_fx_spread,
        coalesce(
            fees['providerCostTransaction']['amount'],
            fees['providerCostTransaction'])::float
            as fees_provider_cost_transaction,
        fees['userRate']::float as fees_user_rate,

        -- Booleans
        iff(result['error'] is not null, 1, 0) as is_error,
        coalesce(
            result['rejection_reason_message'],
            result['error'],
            result['exceptions'][0]['addlInf'],
            result['baiType']['description'],
            result['status_reason'],
            result['items'][0]['errors']['message'])::varchar
            as error_message,
        result['productGroup']['wire']::boolean as is_wire,
        -- Dates

        -- Timestamps
        created_at,
        updated_at,

        -- Semi-structured data
        result,
        fees,
        data,
        exceeded_limits
    from temp_removal
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
