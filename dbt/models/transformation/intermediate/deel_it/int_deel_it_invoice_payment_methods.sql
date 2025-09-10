-- int_deel_it_invoice_payment_methods

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with invoices as (

    /* Get all invoice IDs from the staging layer */
    select id as invoice_id
    from {{ ref('stg_deel_it_public__invoices') }}

),

payments as (

    /* Extract payment information with provider details */
    select
        id,
        created_at,
        payment_session_id,
        provider as payment_provider
    from {{ ref('stg_deel_it_public__payments') }}

),

payment_items as (

    /* Link payments to invoices through payment items for TWO payments */
    select
        payments.id as payment_id,
        payment_items.invoice_id,
        payments.payment_provider,
        row_number() over (
            partition by payment_items.invoice_id
            order by payments.created_at asc, payment_items.id asc
        ) as idx_payment_items
    from {{ ref('stg_deel_it_public__payment_items') }} as payment_items
        inner join payments
            on payment_items.payment_id = payments.id

),

two_payments as (

    /* Get the first payment for each invoice from TWO payment system */
    select
        invoice_id,
        payment_provider
    from payment_items
    where idx_payment_items = 1

),

count_two_payments as (

    /* Count payments and payment methods for TWO payment system */
    select
        invoice_id,
        count(distinct payment_id) as count_two_payments,
        count(distinct payment_provider) as count_two_payment_methods
    from payment_items
    group by invoice_id

),

payment_session_invoices as (

    /* Link payment sessions to invoices */
    select
        invoice_id,
        payment_session_id
    from {{ ref('stg_deel_it_public__payment_session_invoices') }}

),

stripe_sessions as (

    /* Extract Stripe payment session information */
    select
        sessions.id,
        payment_session_invoices.invoice_id,
        payments.payment_provider,
        sessions.payment_method,
        sessions.session_type as payment_session_type,
        row_number() over (
            partition by payment_session_invoices.invoice_id
            order by sessions.created_at asc
        ) as idx_invoice_session
    from {{ ref('stg_deel_it_public__payment_sessions') }} as sessions
        inner join payment_session_invoices
            on sessions.id = payment_session_invoices.payment_session_id
        inner join payments
            on sessions.id = payments.payment_session_id
    where sessions.status = 'succeeded'

),

stripe_payments as (

    /* Get the first Stripe payment session for each invoice */
    select
        invoice_id,
        payment_provider,
        payment_method,
        payment_session_type
    from stripe_sessions
    where idx_invoice_session = 1

),

count_stripe_payments as (

    /* Count Stripe payments and payment methods */
    select
        invoice_id,
        count(distinct id) as count_stripe_payments,
        count(distinct payment_method) as count_stripe_payment_methods
    from stripe_sessions
    group by invoice_id

),

invoice_payment_methods as (

    /* Combine all payment information for each invoice */
    select
        {{ dbt_utils.generate_surrogate_key(['invoices.invoice_id']) }} as unique_key,
        invoices.invoice_id,
        coalesce(
            two_payments.payment_provider,
            stripe_payments.payment_provider
        ) as payment_provider,
        stripe_payments.payment_method,
        stripe_payments.payment_session_type,
        (
            coalesce(count_two_payments.count_two_payments, 0)
            + coalesce(count_stripe_payments.count_stripe_payments, 0)
        ) as count_payments,
        (
            coalesce(count_two_payments.count_two_payment_methods, 0)
            + coalesce(count_stripe_payments.count_stripe_payment_methods, 0)
        ) as count_payment_methods
    from invoices
        left join two_payments
            on invoices.invoice_id = two_payments.invoice_id
        left join count_two_payments
            on invoices.invoice_id = count_two_payments.invoice_id
        left join stripe_payments
            on invoices.invoice_id = stripe_payments.invoice_id
        left join count_stripe_payments
            on invoices.invoice_id = count_stripe_payments.invoice_id

)

select * from invoice_payment_methods where payment_provider is not null
