-- stg_deel_payments__payment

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
        id as payment_id,
        payment_request_id,
        client_ref,
        client_ref rlike '^[0-9]+$' as is_client_ref_numeric,
        -- if client ref is numeric, it means it joins to a withdrawal id
        iff(is_client_ref_numeric = true, client_ref, null)::int as transaction_id,
        -- if client ref is alphanumeric, it means it is a payment, and the payment has a related payment request id
        iff(is_client_ref_numeric = false, client_ref, null)::varchar as payment_client_ref,
        provider_ref,
        coalesce(data['method']['data']['bic'], data['bic'])::varchar as beneficiary_swift,
        data['method']['data']['intermediary']['bic']::varchar as intermediary_swift,
        method_id_old as method_id,
        method_uuid,
        paysend_global_id,
        jpm_ach_trace_id,

        -- Strings
        status,
        iff(provider = 'bts', data['debtorDetails']['provider']::string, provider) as provider,
        manual_provider,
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
        data['debtorDetails'] as debtor_details,
        -- Numerics
        amount,
        settlement_amount,
        fees['exchangeFixed']::float as fees_exchange_fixed,
        fees['exchangeVariable']::float as fees_exchange_variable,
        fees['exchangeTotal']::float as fees_exchange_total,
        fees['fxSpread']::float as fees_fx_spread,
        fees['providerFixed']::float as fees_provider_fixed,
        fees['providerVariable']::float as fees_provider_variable,
        fees['providerCostTransaction']::float as fees_provider_cost_transaction,
        fees['providerCrossBorder']::float as fees_provider_cross_border,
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
        created_at::timestamp as created_at,
        updated_at::timestamp as updated_at,
        initiated_at::timestamp as initiated_at,
        -- Semi-structured data
        try_parse_json(result) as result,
        parse_json(fees) as fees,
        parse_json(data) as data,
        parse_json(exceeded_limits) as exceeded_limits
    from {{ source('deel_payments_stream', 'payment') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
