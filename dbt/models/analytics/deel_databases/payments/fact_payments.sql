{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "payments",
    tags = ["payments", "transform"]
)}}

with repayments as (
    select
        adv.advance_id,
        sum(abs(t.amount)) as repayment_amount
    from
        {{ active_snapshot('advances_snapshot') }} adv
        left join {{ active_snapshot('transactions_snapshot') }} t
            on t.advance_id = adv.advance_id
            and t.transaction_type = 'pay_out'
    group by 1
)

select 
    payment_id,
    status,
    provider,
    provider_ref,
    amount,
    currency,
    settlement_amount,
    settlement_currency,
    result,
    client_ref,
    fees,
    data,
    coalesce(data['method']['data']['bic']::varchar, data['bic']::varchar) as beneficiary_swift,
    data['method']['data']['intermediary']['bic']::varchar as intermediary_swift,
    data['method']['data']['currency']:varchar as bank_data_currency,
    case
        when result['error'] is not null then 1
        else 0
    end as is_error,
    coalesce(result['rejection_reason_message']::varchar, result['error']::varchar, result['exceptions'][0]['addlInf']::varchar, result['baiType']['description']::varchar, result['status_reason']::varchar) as error_message,
    created_at,
    updated_at,
    deleted_at
from 
    {{ active_snapshot('payment_snapshot') }}
