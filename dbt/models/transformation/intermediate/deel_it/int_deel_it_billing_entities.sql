-- int_deel_it_billing_entities

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_billing_entities as (

    select
        id,
        organization_id,
        created_at,
        created_date,
        billing_entity_name,
        billing_address_id,
        status,
        is_contract_signed,
        currency,
        countries,
        payment_terms,
        vat_number,
        registered_company_number,
        is_default,
        two_spreadsheet_enabled,
        two_api_enabled,
        two_credit_decision,
        two_monthly_credit_amount,
        two_monthly_credit_currency,
        two_credit_months,
        two_credit_checked_at,
        two_first_plan_email_sent,
        two_recourse_limit_amount,
        two_recourse_limit_currency
    from {{ ref('stg_deel_it_public__billing_entities') }}

),

addresses as (

    select
        id,
        state,
        country_code,
        country_name,
        region,
        is_core
    from {{ ref('int_deel_it_addresses') }}

),

billing_entities_with_country as (

    select
        raw_billing_entities.id,
        raw_billing_entities.organization_id,
        raw_billing_entities.created_at,
        raw_billing_entities.created_date,
        raw_billing_entities.billing_entity_name,
        raw_billing_entities.billing_address_id,
        raw_billing_entities.status,
        raw_billing_entities.is_contract_signed,
        raw_billing_entities.currency,
        raw_billing_entities.countries,
        raw_billing_entities.payment_terms,
        raw_billing_entities.vat_number,
        raw_billing_entities.registered_company_number,
        raw_billing_entities.is_default,
        addresses.state as billing_entity_state,
        addresses.country_code as billing_entity_country_code,
        addresses.country_name as billing_entity_country_name,
        addresses.region as billing_entity_region,
        addresses.is_core as billing_entity_region_is_core,
        raw_billing_entities.two_spreadsheet_enabled,
        raw_billing_entities.two_api_enabled,
        raw_billing_entities.two_credit_decision,
        raw_billing_entities.two_monthly_credit_amount,
        raw_billing_entities.two_monthly_credit_currency,
        raw_billing_entities.two_credit_months,
        raw_billing_entities.two_credit_checked_at,
        raw_billing_entities.two_first_plan_email_sent,
        raw_billing_entities.two_recourse_limit_amount,
        raw_billing_entities.two_recourse_limit_currency
    from raw_billing_entities
        left join addresses
            on raw_billing_entities.billing_address_id = addresses.id

),

default_billing_entity_countries as (

    select
        billing_entities_with_country.organization_id,
        billing_entities_with_country.billing_entity_country_name as billing_entity_default_country_name,
        billing_entities_with_country.billing_entity_region as billing_entity_default_country_region
    from billing_entities_with_country
    where billing_entities_with_country.is_default
    qualify row_number() over (
        partition by billing_entities_with_country.organization_id
        order by billing_entities_with_country.created_at desc
    ) = 1

),

final as (

    select
        billing_entities_with_country.id,
        billing_entities_with_country.organization_id,
        billing_entities_with_country.billing_entity_name,
        billing_entities_with_country.billing_address_id,
        billing_entities_with_country.status,
        billing_entities_with_country.created_at,
        billing_entities_with_country.created_date,
        billing_entities_with_country.is_contract_signed,
        billing_entities_with_country.currency,
        billing_entities_with_country.countries,
        billing_entities_with_country.payment_terms,
        billing_entities_with_country.vat_number,
        billing_entities_with_country.registered_company_number,
        billing_entities_with_country.is_default,
        billing_entities_with_country.billing_entity_state,
        billing_entities_with_country.billing_entity_country_code,
        billing_entities_with_country.billing_entity_country_name,
        billing_entities_with_country.billing_entity_region,
        billing_entities_with_country.billing_entity_region_is_core,
        default_billing_entity_countries.billing_entity_default_country_name,
        default_billing_entity_countries.billing_entity_default_country_region,
        billing_entities_with_country.two_spreadsheet_enabled,
        billing_entities_with_country.two_api_enabled,
        billing_entities_with_country.two_credit_decision,
        billing_entities_with_country.two_monthly_credit_amount,
        billing_entities_with_country.two_monthly_credit_currency,
        billing_entities_with_country.two_credit_months,
        billing_entities_with_country.two_credit_checked_at,
        billing_entities_with_country.two_first_plan_email_sent,
        billing_entities_with_country.two_recourse_limit_amount,
        billing_entities_with_country.two_recourse_limit_currency
    from billing_entities_with_country
        left join default_billing_entity_countries
            on billing_entities_with_country.organization_id = default_billing_entity_countries.organization_id

)

select * from final
