-- fact_deel_it_invoice_entries.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_it',
    tags = ['hofy'],
) }}

with final as (

    select

        -- ids
        invoice_entry_id_generated, -- this is largely for invoice entries with deferred billing as we have 'deferred', and thus, repeated a single entry into the number of fanned months. 
        billing_entity_id,
        contract_addon_id,
        contract_id,
        hofy_subsidiary_id,
        id,
        invoice_id,
        order_id,
        organization_id,
        purchase_contract_id,
        rental_contract_id,
        repayment_plan_id,
        deel_invoice_id,
        invoicing_subsidiary_id,
        revenue_stream_id,
        deel_organization_uuid,
        partner_organization_id,

        -- strings
        billing_entity_address_state,
        billing_entity_country_code,
        billing_entity_country_name,
        billing_entity_country_region,
        billing_entity_name,
        company_size_segment,
        end_user_address_state,
        end_user_country_code,
        end_user_country_name,
        end_user_country_region,
        hofy_subsidiary_name,
        invoice_description,
        invoice_entry_type,
        invoice_reference,
        invoice_status,
        invoice_two_funding_status,
        new_revenue_type,
        organization_name,
        payment_method,
        payment_provider,
        payment_schema,
        payment_session_type,
        price_currency,
        repayment_plan_type,
        tax_code,
        tax_vat_code,
        vat_number,
        invoicing_subsidiary_currency,
        revenue_stream_name,

        -- numerics
        exchange_rate_from_local_currency_to_eur,
        exchange_rate_from_local_currency_to_gbp,
        exchange_rate_from_local_currency_to_usd,
        price_amount,
        quantity,
        revenue,
        revenue_eur,
        revenue_gbp,
        revenue_usd,
        tax_amount,
        tax_rate,
        invoicing_subsidiary_exchange_rate,
        actual_fanned_months,

        -- booleans
        is_billing_entity_country_core,
        is_end_user_country_core,
        is_invoiced,
        is_two_invoice,
        has_overlap_at_deel_invoices,
        is_deferred_and_service_end_date_defaulted,
        is_deferred_and_service_start_date_defaulted,
        is_deel,
        is_organization_on_deel,

        -- dates
        created_at,
        exchange_rate_date,
        invoice_date,
        invoice_time,
        revenue_date, 
        date_service_start, 
        date_service_end

    from {{ ref('stg_hofy_s3__invoice_entries') }}

)

select * from final
