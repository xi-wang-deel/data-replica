-- int_deel_it_request_approvals

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with requests as (

    select
        id,
        status
    from {{ ref('stg_deel_it_public__orders') }}
    where
        status != 'cancelled'
        and (
            temp_generated_field is null
            or temp_generated_field != true
        ) /* Filter out system-generated test orders */

),

request_items as (

    select
        id,
        order_id,
        is_approved
    from {{ ref('stg_deel_it_public__order_items') }}
    where status != 'cancelled'

),

final as (

    select
        requests.id as order_id,
        /* Fully approved: order status is approved AND all items are approved */
        requests.status = 'approved'
        and exists (
            select 1
            from request_items
            where
                request_items.order_id = requests.id
                and request_items.is_approved
        )
        and not exists (
            select 1
            from request_items
            where
                request_items.order_id = requests.id
                and not request_items.is_approved
        ) as was_request_fully_approved,
        requests.status = 'approved'
        and exists (
            select 1
            from request_items
            where
                request_items.order_id = requests.id
                and request_items.is_approved
        )
        and exists (
            select 1
            from request_items
            where
                request_items.order_id = requests.id
                and not request_items.is_approved
        ) as was_request_partially_approved,
        requests.status = 'declined'
        or (
            not exists (
                select 1
                from request_items
                where
                    request_items.order_id = requests.id
                    and request_items.is_approved
            )
            and exists (
                select 1
                from request_items
                where
                    request_items.order_id = requests.id
                    and not request_items.is_approved
            )
        ) as was_request_fully_disapproved
    from requests

)

select *
from final
