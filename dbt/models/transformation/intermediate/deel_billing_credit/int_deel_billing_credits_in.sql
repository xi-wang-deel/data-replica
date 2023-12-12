-- int_deel_billing_credits_in.sql
-- Payments in data model to capture logic involving billing credits given to Deel's clients
-- The current source for Deel billing credit data is from profile_events

{{
  config(
    materialized = 'table',
    unique_key = 'balance_transaction_id',
    schema = 'payments',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        events.payload['feeBalanceTransactionId'] as balance_transaction_id,
        events.actor_id,
        events.payload['organizationId'] as organization_id,

        -- Strings
        orgs.name as organization_name,
        orgs.csm,
        users.email as actor_email,
        events.payload['reason']::text as granted_reason,
        events.type,

        -- Numerics
        events.payload['amount'] as credit_amount,

        -- Dates
        date_trunc('month', events.created_at)::date as created_month,
        events.created_at::date as created_date,

        -- Semi-structured data
        events.payload as detailed_payload

    from {{ ref('stg_deel_public__profile_events') }} as events
        left join {{ ref('stg_deel_public__users') }} as users
            on events.actor_id = users.user_id
        left join {{ ref('dim_organization') }} as orgs
            on events.payload['organizationId'] = orgs.organization_id
    where
        true
        and events.type = 'deel_credits.granted'
)

select *
from final
