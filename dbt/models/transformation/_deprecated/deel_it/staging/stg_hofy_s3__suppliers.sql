-- stg_hofy_s3__suppliers.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'dim_suppliers') }}

),

final as (

    select
        "allowed_currencies" as allowed_currencies,
        "countries" as countries,
        "created_at"::timestamp as created_at,
        "credit_limit_amount" as credit_limit_amount,
        "id" as id,
        "legal_name" as legal_name,
        "payment_term" as payment_term,
        "primary_currency" as primary_currency,
        "supplier_billing_country_code" as supplier_billing_country_code,
        "supplier_billing_country_name" as supplier_billing_country_name,
        "supplier_name" as supplier_name,
        "supplier_type" as supplier_type,
        "unlimited_credit" as unlimited_credit

    from source

)

select * from final
