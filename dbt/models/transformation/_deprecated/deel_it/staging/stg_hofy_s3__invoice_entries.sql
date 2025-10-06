-- stg_hofy_s3__invoice_entries.sql
{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_invoice_entries') }}

),

final as (

    select
        "invoice_entry_id_generated" as invoice_entry_id_generated,
        "actual_fanned_months" as actual_fanned_months,
        "billing_entity_address_state" as billing_entity_address_state,
        "billing_entity_country_code" as billing_entity_country_code,
        "billing_entity_country_name" as billing_entity_country_name,
        "billing_entity_country_region" as billing_entity_country_region,
        "billing_entity_id" as billing_entity_id,
        "billing_entity_name" as billing_entity_name,
        "company_size_segment" as company_size_segment,
        "contract_addon_id" as contract_addon_id,
        "contract_id" as contract_id,
        "created_at" as created_at,
        "deel_invoice_id" as deel_invoice_id,
        "end_user_address_state" as end_user_address_state,
        "end_user_country_code" as end_user_country_code,
        "end_user_country_name" as end_user_country_name,
        "end_user_country_region" as end_user_country_region,
        "exchange_rate_date" as exchange_rate_date,
        "exchange_rate_from_local_currency_to_eur" as exchange_rate_from_local_currency_to_eur,
        "exchange_rate_from_local_currency_to_gbp" as exchange_rate_from_local_currency_to_gbp,
        "exchange_rate_from_local_currency_to_usd" as exchange_rate_from_local_currency_to_usd,
        "has_overlap_at_deel_invoices" as has_overlap_at_deel_invoices,
        "hofy_subsidiary_id" as hofy_subsidiary_id,
        "hofy_subsidiary_name" as hofy_subsidiary_name,
        "id" as id,
        "invoice_date" as invoice_date,
        "invoice_description" as invoice_description,
        "invoice_entry_type" as invoice_entry_type,
        "invoice_id" as invoice_id,
        "invoice_reference" as invoice_reference,
        "invoice_status" as invoice_status,
        "invoice_time" as invoice_time,
        "invoice_two_funding_status" as invoice_two_funding_status,
        "invoicing_subsidiary_currency" as invoicing_subsidiary_currency,
        "invoicing_subsidiary_exchange_rate" as invoicing_subsidiary_exchange_rate,
        "invoicing_subsidiary_id" as invoicing_subsidiary_id,
        "is_billing_entity_country_core" as is_billing_entity_country_core,
        "is_deferred_and_service_end_date_defaulted" as is_deferred_and_service_end_date_defaulted,
        "is_deferred_and_service_start_date_defaulted" as is_deferred_and_service_start_date_defaulted,
        "revenue_recognition_start_on" as date_service_start,
        "revenue_recognition_end_on" as date_service_end,
        "is_end_user_country_core" as is_end_user_country_core,
        "is_invoiced" as is_invoiced,
        "is_two_invoice" as is_two_invoice,
        "new_revenue_type" as new_revenue_type,
        "order_id" as order_id,
        "organization_id" as organization_id,
        "organization_name" as organization_name,
        "payment_method" as payment_method,
        "payment_provider" as payment_provider,
        "payment_schema" as payment_schema,
        "payment_session_type" as payment_session_type,
        "price_amount" as price_amount,
        "price_currency" as price_currency,
        "purchase_contract_id" as purchase_contract_id,
        "quantity" as quantity,
        "rental_contract_id" as rental_contract_id,
        "repayment_plan_id" as repayment_plan_id,
        "repayment_plan_type" as repayment_plan_type,
        "revenue" as revenue,
        "revenue_date" as revenue_date,
        "revenue_eur" as revenue_eur,
        "revenue_gbp" as revenue_gbp,
        "revenue_stream_id" as revenue_stream_id,
        "revenue_stream_name" as revenue_stream_name,
        "revenue_usd" as revenue_usd,
        "tax_amount" as tax_amount,
        "tax_code" as tax_code,
        "tax_rate" as tax_rate,
        "tax_vat_code" as tax_vat_code,
        "vat_number" as vat_number,
        "is_deel" as is_deel,
        "deel_uuid" as deel_organization_uuid,
        "is_deel_it_organization" as is_organization_on_deel, 
        "partner_organization_id" as partner_organization_id 

    from source

)

select * from final
