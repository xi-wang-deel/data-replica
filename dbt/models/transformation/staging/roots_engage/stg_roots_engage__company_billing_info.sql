-- stg_roots_engage__company_billing_info.sql

{{
  config(
    materialized = 'view',
    schema = 'roots_engage',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        uuid as billing_id,
        company_id,
        stripe_customer_id,
        stripe_subscription_id,

        -- Strings
        case
          when status = upper('nw') then initcap('new')
          when status = upper('tr') then initcap('trial')
          when status = upper('fr') then initcap('free')
          when status = upper('ac') then initcap('active')
            else initcap('inactive')
        end as status,
        override_status,
        billing_email,

        -- Numerics
        override_max_bot_count,
        billed_seats,

        -- Booleans
        referrer_given_credit as is_referrer_given_credit,
        launched as is_launched,

        -- Dates
        cancel_subscription_on as cancel_subscription_date,

        -- Timestamps
        account_start_time as account_started_at,
        created_at

        -- Semi-structured data

    from {{ source('engage_engage', 'roots_companybillinginfo') }}
    where _fivetran_deleted = false
)

select *
from final


