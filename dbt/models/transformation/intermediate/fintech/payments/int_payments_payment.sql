-- int_payments_payment.sql

{{
  config(
    materialized = 'table',
    unique_key = 'payment_id',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

-- we want to identify payments that were retried due to bank details failure
with retried_prs as (
    select distinct payment_request_id
    from {{ ref('base_deel_payments__payment') }}
    where
        status = 'RETRIED'
        and payment_request_id is not null
),

-- we will not consider payment requests with > 1 succeeded payment
-- these will be payments to different accounts, split by funds distribution
-- there are only about 400 of these as of 07/08/25, less than 3% of total, so we are fine with excluding them
unique_succeeded_payment_prs as (
    select payment_request_id
    from {{ ref('base_deel_payments__payment') }}
    group by 1
    having count(distinct iff(status = 'SUCCEEDED', payment_id, null)) = 1
),

-- for the rest of payment requests, we will always take last succeeded and last retried
-- if method uuid is different, we consider bank details as having changed
relevant_prs as (
    select *
    from {{ ref('base_deel_payments__payment') }}
    where
        payment_request_id in (select * from retried_prs)
        and payment_request_id in (select * from unique_succeeded_payment_prs)
),

payment_method_status as (
    select
        payment_request_id,
        payment_id,
        created_at,
        method_uuid,
        status,
        -- we use status as the fallback for ordering, since we can see cases of successful payments
        -- with the same created at, but the succeeded payment has the smaller payment id
        lag(method_uuid) over (partition by payment_request_id order by created_at asc, status asc) as previous_payment_method_uuid,
        lag(status) over (partition by payment_request_id order by created_at asc, status asc) as previous_payment_status,
        method_uuid != previous_payment_method_uuid as has_retry_new_method,
        status = 'SUCCEEDED' and previous_payment_status = 'RETRIED' as is_successful_retry,
        has_retry_new_method = true and is_successful_retry = true as is_successful_retry_new_bank_details
    from relevant_prs
),

final as (
    select
        -- IDs
        p.payment_id,
        p.payment_request_id,
        p.transaction_id,
        p.client_ref,
        p.payment_client_ref,

        p.provider_ref,
        p.beneficiary_swift,
        p.intermediary_swift,
        p.method_id,
        p.method_uuid,
        p.paysend_global_id,
        p.jpm_ach_trace_id,

        -- Strings
        p.status,
        p.provider,
        p.currency,
        p.to_currency,
        p.fx_rate_currency,
        p.settlement_currency,
        p.bank_data_currency,
        p.country,
        p.legal_type,
        p.account_type,
        p.payment_type,
        p.payment_method_aba,
        p.uetr,
        p.client_type,

        -- Numerics
        p.amount,
        p.settlement_amount,
        p.fees_exchange_fixed,
        p.fees_exchange_variable,
        p.fees_exchange_total,
        p.fees_fx_spread,
        p.fees_provider_fixed,
        p.fees_provider_variable,
        p.fees_provider_cost_transaction,
        p.fees_provider_cross_border,
        p.fees_user_rate,
        p.funds_distribution,

        -- Booleans
        p.is_error,
        p.error_message,
        p.is_wire,
        p.is_treasury_transfer_payment,
        p.is_payment_request_part_payment,
        p.method_uuid != pms.previous_payment_method_uuid as has_retry_new_method,
        p.status = 'SUCCEEDED' and pms.previous_payment_status = 'RETRIED' as is_successful_retry,
        pms.has_retry_new_method = true and pms.is_successful_retry = true as is_successful_retry_new_bank_details,

        -- Dates

        -- Timestamps
        p.created_at,
        p.updated_at,

        -- Semi-structured data
        p.result,
        p.fees,
        p.data,
        p.exceeded_limits
    from {{ ref('base_deel_payments__payment') }} as p
        left join payment_method_status as pms
            on p.payment_id = pms.payment_id
)

select *
from final
