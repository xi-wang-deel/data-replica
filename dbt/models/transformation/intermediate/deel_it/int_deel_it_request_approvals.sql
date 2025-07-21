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
        )

),

request_items as (

    select
        id,
        order_id,
        is_approved
    from {{ ref('stg_hofy_s3__request_items') }}
    where status != 'cancelled'

),

final as (

    select
        requests.id as order_id,
        coalesce(
            requests.status = 'approved'
            and requests.id in (
                select request_items.order_id
                from request_items
                where request_items.is_approved
            )
            and requests.id not in (
                select request_items.order_id
                from request_items
                where not request_items.is_approved
            ),
            false
        ) as was_request_fully_approved,
        coalesce(
            requests.status = 'approved'
            and requests.id in (
                select request_items.order_id
                from request_items
                where request_items.is_approved
            )
            and requests.id in (
                select request_items.order_id
                from request_items
                where not request_items.is_approved
            ),
            false
        ) as was_request_partially_approved,
        coalesce(
            requests.status = 'declined'
            or (
                requests.id not in (
                    select request_items.order_id
                    from request_items
                    where request_items.is_approved
                )
                and requests.id in (
                    select request_items.order_id
                    from request_items
                    where not request_items.is_approved
                )
            ),
            false
        ) as was_request_fully_disapproved
    from requests

)

select *
from final
