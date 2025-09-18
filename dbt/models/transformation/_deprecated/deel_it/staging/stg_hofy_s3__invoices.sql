-- stg_hofy_s3__invoices.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_invoices') }}

),

final as (

    select
        "age_in_days" as age_in_days,
        "age_in_months" as age_in_months,
        "amount_paid" as amount_paid,
        "amount_paid_gbp" as amount_paid_gbp,
        "billing_entity_country_code" as billing_entity_country_code,
        "billing_entity_country_name" as billing_entity_country_name,
        "billing_entity_country_region" as billing_entity_country_region,
        "billing_entity_id" as billing_entity_id,
        "billing_entity_name" as billing_entity_name,
        "count_payment_methods" as count_payment_methods,
        "count_payments" as count_payments,
        "days_overdue" as days_overdue,
        "days_to_receive_payment" as days_to_receive_payment,
        "draft_on" as draft_on,
        "due_date" as due_date,
        "exchange_rate_from_local_currency_to_gbp" as exchange_rate_from_local_currency_to_gbp,
        "hofy_or_two_invoice_type" as hofy_or_two_invoice_type,
        "hofy_quarter_name" as hofy_quarter_name,
        "hofy_quarter_reverse_age_sequence" as hofy_quarter_reverse_age_sequence,
        "hofy_quarter_start_date" as hofy_quarter_start_date,
        "hofy_subsidiary_alias" as hofy_subsidiary_alias,
        "hofy_subsidiary_id" as hofy_subsidiary_id,
        "hofy_subsidiary_name" as hofy_subsidiary_name,
        "id" as id,
        "invoice_reference" as invoice_reference,
        "invoice_time" as invoice_time,
        "is_billing_entity_country_core" as is_billing_entity_country_core,
        "is_credit_note" as is_credit_note,
        "is_two_invoice" as is_two_invoice,
        "open_balance" as open_balance,
        "open_balance_gbp" as open_balance_gbp,
        "open_on" as open_on,
        "organization_id" as organization_id,
        "organization_name" as organization_name,
        "overdue_on" as overdue_on,
        "paid_on" as paid_on,
        "payment_method" as payment_method,
        "payment_provider" as payment_provider,
        "payment_session_type" as payment_session_type,
        "payment_terms" as payment_terms,
        "payment_terms_in_days" as payment_terms_in_days,
        "payment_timing" as payment_timing,
        "price_currency" as price_currency,
        "processing_payment_on" as processing_payment_on,
        "status" as status,
        "total_price_amount" as total_price_amount,
        "total_price_amount_gbp" as total_price_amount_gbp,
        "two_amount_paid" as two_amount_paid,
        "two_amount_paid_gbp" as two_amount_paid_gbp,
        "two_invoice_type" as two_invoice_type,
        "two_non_recourse_amount" as two_non_recourse_amount,
        "two_payment_reference" as two_payment_reference,
        "two_recourse_amount" as two_recourse_amount,
        "voided_on" as voided_on,
        "was_paid_late" as was_paid_late

    from source

)

select * from final
