-- int_deel_it_request_items

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_order_items as (

    select
        id,
        order_id,
        status,
        status_updated_at,
        is_approved,
        created_by,
        created_at,
        updated_by,
        updated_at,
        variant_id,
        rental_term,
        assignment_id,
        acquisition_type,
        budget_amount,
        budget_currency,
        payment_schema,
        service_bundle_id,
        service_payment_schema,
        warranty_bundle_id,
        warranty_payment_schema,
        express_delivery_requested
    from {{ ref('stg_deel_it_public__order_items') }}
    where status != 'cancelled'

),

request_approvals as (

    select
        order_id,
        was_request_fully_approved,
        was_request_partially_approved,
        was_request_fully_disapproved
    from {{ ref('int_deel_it_request_approvals') }}

),

final as (

    select
        raw_order_items.id,
        raw_order_items.order_id,
        raw_order_items.status,
        raw_order_items.status_updated_at,
        raw_order_items.is_approved,
        raw_order_items.created_by,
        raw_order_items.created_at,
        raw_order_items.updated_by,
        raw_order_items.updated_at,
        raw_order_items.variant_id,
        raw_order_items.rental_term,
        raw_order_items.assignment_id,
        raw_order_items.acquisition_type,
        raw_order_items.budget_amount,
        raw_order_items.budget_currency,
        raw_order_items.payment_schema,
        raw_order_items.service_bundle_id,
        raw_order_items.service_payment_schema,
        raw_order_items.warranty_bundle_id,
        raw_order_items.warranty_payment_schema,
        raw_order_items.express_delivery_requested,
        request_approvals.was_request_fully_approved,
        request_approvals.was_request_partially_approved,
        request_approvals.was_request_fully_disapproved
    from raw_order_items
        left join request_approvals
            on raw_order_items.order_id = request_approvals.order_id

)

select *
from final
