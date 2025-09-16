-- stg_deel_public__automation_approval_results.sql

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
        id::int as automation_approval_result_id,
        rule_id::int as rule_id,
        resource_id::int as resource_id,
        context['previousPaymentId']::int as previous_payment_id,

        -- Strings
        context['previousPaymentStatus']::text as previous_payment_status,
        context['lastPaymentAttemptStatus']::text as last_payment_attempt_status,
        rejection_reason::text as rejection_reason,

        -- Numerics
        context['limitInUsd']::number(12,2) as limit_in_usd,
        context['paymentAmountInUsd']::number(12,2) as payment_amount_in_usd,

        -- Booleans
        success::boolean as is_success,
        context['previousInvoiceIsPaidOrIsFirstTime']::boolean as is_previous_invoice_paid_or_first_time,
        context['hasAtLeastOneChildInvoice']::boolean as has_at_least_one_child_invoice,
        context['hasEorInTeam']::boolean as has_eor_in_team,
        context['hasFinalPayments']::boolean as has_final_payments,
        context['hasOnlyOneTeam']::boolean as has_only_one_team,
        context['isFirstAttemptOrLastAttemptSucceeded']::boolean as is_first_attempt_or_last_attempt_succeeded,
        context['isRootInvoice']::boolean as is_root_invoice,
        "_meta/op" = 'd' as _fivetran_deleted,

        -- Dates

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        null as deleted_at, -- added as null to avoid downstream errors
        flow_published_at::timestamp_tz as _fivetran_synced,

        -- Semi-structured data
        parse_json(context) as context
    from {{ source('deel_public_stream', 'automation_approval_results') }}
    where "_meta/op" != 'd'
)

select *
from final
