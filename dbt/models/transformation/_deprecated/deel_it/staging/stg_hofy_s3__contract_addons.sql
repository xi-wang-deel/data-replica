-- stg_hofy_s3__contract_addons.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_contract_addons') }}

),

final as (

    select
        "active_on" as active_on,
        "addon_id" as addon_id,
        "addon_name" as addon_name,
        "addon_type" as addon_type,
        "billing_end_date"::date as billing_end_date,
        "billing_entity_id" as billing_entity_id,
        "billing_entity_name" as billing_entity_name,
        "billing_start_date"::date as billing_start_date,
        "contract_id" as contract_id,
        "country_code" as country_code,
        "country_name" as country_name,
        "created_date" as created_date,
        "custom_discount" as custom_discount,
        "custom_discount_value_amount" as custom_discount_value_amount,
        "duration" as duration,
        "hofy_subsidiary_id" as hofy_subsidiary_id,
        "hofy_subsidiary_name" as hofy_subsidiary_name,
        "id" as id,
        "initial_duration" as initial_duration,
        "is_core" as is_core,
        "is_loaner_addon" as is_loaner_addon,
        "is_premium" as is_premium,
        "list_price" as list_price,
        "monthly_price_amount" as monthly_price_amount,
        "organization_id" as organization_id,
        "organization_name" as organization_name,
        "payment_schema" as payment_schema,
        "payment_schema_discount" as payment_schema_discount,
        "price_currency" as price_currency,
        "purchase_contract_id" as purchase_contract_id,
        "region" as region,
        "rental_contract_id" as rental_contract_id,
        "status" as status,
        "tcv" as tcv,
        "total_contract_current_value_amount" as total_contract_current_value_amount,
        "total_contract_current_value_currency" as total_contract_current_value_currency,
        "total_contract_current_value_gbp" as total_contract_current_value_gbp,
        "total_contract_current_value_usd" as total_contract_current_value_usd,
        "total_contract_initial_value_amount" as total_contract_initial_value_amount,
        "total_contract_initial_value_currency" as total_contract_initial_value_currency,
        "total_contract_initial_value_gbp" as total_contract_initial_value_gbp,
        "total_contract_initial_value_usd" as total_contract_initial_value_usd,
        "total_discount" as total_discount

    from source

)

select * from final
