-- fact_deel_it_invoices.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['bi_daily'],
) }}
with raw_invoices as (

    select
        id,
        invoice_reference,
        organization_id,
        organization_name,
        invoice_time,
        hofy_quarter_start_date,
        hofy_quarter_name,
        hofy_quarter_reverse_age_sequence,
        payment_terms,
        payment_terms_in_days,
        due_date,
        status,
        is_credit_note,
        draft_on,
        open_on,
        processing_payment_on,
        paid_on,
        overdue_on,
        voided_on,
        age_in_days,
        age_in_months,
        days_to_receive_payment,
        days_overdue,
        payment_timing,
        was_paid_late,
        price_currency,
        total_price_amount,
        amount_paid,
        two_amount_paid,
        open_balance,
        exchange_rate_from_local_currency_to_gbp,
        total_price_amount_gbp,
        amount_paid_gbp,
        two_amount_paid_gbp,
        open_balance_gbp,
        is_two_invoice,
        two_payment_reference,
        hofy_subsidiary_id,
        hofy_subsidiary_name,
        hofy_subsidiary_alias,
        billing_entity_id,
        billing_entity_name,
        billing_entity_country_code,
        billing_entity_country_name,
        billing_entity_country_region,
        is_billing_entity_country_core,
        two_invoice_type,
        two_recourse_amount,
        two_non_recourse_amount,
        hofy_or_two_invoice_type
    from {{ ref('int_deel_it_invoices') }}

),

payment_methods as (

    select
        invoice_id,
        payment_method,
        payment_provider,
        payment_session_type,
        count_payments,
        count_payment_methods
    from {{ ref('int_deel_it_invoice_payment_methods') }}

),

invoices as (

    select
        raw_invoices.*,
        payment_methods.payment_provider,
        payment_methods.payment_method,
        payment_methods.payment_session_type,
        payment_methods.count_payments,
        payment_methods.count_payment_methods
    from raw_invoices
        left join payment_methods
            on raw_invoices.id = payment_methods.invoice_id

),

final as (

    select

        -- ids
        billing_entity_id,
        hofy_subsidiary_id,
        id,
        organization_id,

        -- strings
        billing_entity_country_code,
        billing_entity_country_name,
        billing_entity_country_region,
        billing_entity_name,
        hofy_or_two_invoice_type,
        hofy_quarter_name,
        hofy_subsidiary_alias,
        hofy_subsidiary_name,
        invoice_reference,
        organization_name,
        payment_method,
        payment_provider,
        payment_session_type,
        payment_terms,
        payment_timing,
        price_currency,
        status,
        two_invoice_type,
        two_payment_reference,

        -- numerics
        age_in_days,
        age_in_months,
        amount_paid,
        amount_paid_gbp,
        count_payment_methods,
        count_payments,
        days_overdue,
        days_to_receive_payment,
        exchange_rate_from_local_currency_to_gbp,
        hofy_quarter_reverse_age_sequence,
        open_balance,
        open_balance_gbp,
        payment_terms_in_days,
        total_price_amount,
        total_price_amount_gbp,
        two_amount_paid,
        two_amount_paid_gbp,
        two_non_recourse_amount,
        two_recourse_amount,

        -- booleans
        is_billing_entity_country_core,
        is_credit_note,
        is_two_invoice,
        was_paid_late,

        -- dates
        draft_on,
        due_date,
        hofy_quarter_start_date,
        invoice_time,
        open_on,
        overdue_on,
        paid_on,
        processing_payment_on,
        voided_on

    from invoices

)

select * from final
