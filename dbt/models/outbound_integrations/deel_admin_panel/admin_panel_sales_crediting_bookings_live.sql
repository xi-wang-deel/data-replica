-- admin_panel_sales_crediting_bookings_live.sql

{{ config(
    materialized = 'view',
    transient = true,
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'deel_admin_panel',
    tags = ['deel_admin_panel', 'hourly']
) }}

with final as (
    select
        uid,
        is_credited,
        is_superseding,
        is_product_credit_eligible,
        is_signed,
        is_closed_won,
        is_synced,
        is_payment_initiated,
        has_valid_contract,
        crediting_month,
        organization_id,
        company_name,
        opportunity_id,
        quote_number,
        quote_status,
        prepaid_contract_ids,
        crediting_owner_type,
        quote_payment_frequency,
        quote_agreement_term,
        product_name_sfdc,
        product_category_comp,
        product_credit_type,
        is_product_sor,
        closed_won_date,
        signed_date,
        first_contract_created_date,
        first_payment_date,
        crediting_date,
        year_1,
        year_2,
        year_3,
        year_4,
        year_5,
        crediting_owner_id,
        crediting_owner_name,
        crediting_owner_email,
        updated_at,
        is_deleted_uid
    from {{ ref('int_sales_crediting_bookings_live_outbound') }}
    where is_included_in_outbound and is_mass_change = false
)

select * from final
