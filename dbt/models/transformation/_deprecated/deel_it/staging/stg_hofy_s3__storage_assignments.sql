-- stg_hofy_s3__storage_assignments.sql

{{
  config(
    materialized = 'view',
    schema = 'hofy_s3',
    tags = ['hofy'],
    enabled = false
  )
}}

with source as (

    select * from {{ source('hofy_s3', 'fct_storage_assignments') }}

),

final as (

    select
        "activation_fee_amount" as activation_fee_amount,
        "activation_fee_currency" as activation_fee_currency,
        "activation_fee_gbp" as activation_fee_gbp,
        "at_warehouse_on" as at_warehouse_on,
        "billing_entity_name" as billing_entity_name,
        "collection_cancelled_at" as collection_cancelled_at,
        "collection_country" as collection_country,
        "collection_pending_at"::timestamp as collection_pending_at,
        "collection_with_courier_on" as collection_with_courier_on,
        "contract_type" as contract_type,
        "delivered_on" as delivered_on,
        "delivery_country" as delivery_country,
        "delivery_pending_at"::timestamp as delivery_pending_at,
        "delivery_with_courier_on" as delivery_with_courier_on,
        "hofy_subsidiary_name" as hofy_subsidiary_name,
        "id" as id,
        "item_id" as item_id,
        "management_contract_country" as management_contract_country,
        "management_contract_id" as management_contract_id,
        "organization_id" as organization_id,
        "organization_name" as organization_name,
        "ownership" as ownership,
        "product_brand" as product_brand,
        "product_name" as product_name,
        "status" as status,
        "storage_assignment_sequence" as storage_assignment_sequence,
        "storage_monthly_fee_amount" as storage_monthly_fee_amount,
        "storage_monthly_fee_currency" as storage_monthly_fee_currency,
        "storage_monthly_fee_gbp" as storage_monthly_fee_gbp,
        "warehouse_name" as warehouse_name

    from source

)

select * from final
