-- int_deel_it_requests

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_requests as (

    select
        id,
        public_id,
        status,
        user_id,
        created_by,
        created_at,
        decision_by,
        decision_at,
        updated_by,
        updated_at,
        delivery_address_id,
        residence_address_id,
        delivery_fee_amount,
        delivery_fee_currency,
        express_delivery_fee_amount,
        express_delivery_fee_currency,
        auto_approved,
        note,
        is_manager_order
    from {{ ref('stg_deel_it_public__orders') }}
    where
        status != 'cancelled'
        and (
            temp_generated_field is null
            or temp_generated_field != true
        )

),

users as (

    select
        id as user_id,
        organization_id
    from {{ ref('stg_deel_it_public__users') }}

),

addresses as (

    select
        id as address_id,
        country_code,
        country_name,
        region,
        is_core
    from {{ ref('int_deel_it_addresses') }}

),

request_approvals as (

    select
        order_id,
        was_request_fully_approved,
        was_request_partially_approved,
        was_request_fully_disapproved
    from {{ ref('int_deel_it_request_approvals') }}

),

requests as (

    select
        raw_requests.id,
        raw_requests.public_id,
        raw_requests.status,
        raw_requests.user_id,
        raw_requests.created_by,
        raw_requests.created_at,
        raw_requests.decision_by,
        raw_requests.decision_at,
        raw_requests.updated_by,
        raw_requests.updated_at,
        raw_requests.delivery_address_id,
        raw_requests.residence_address_id,
        raw_requests.delivery_fee_amount,
        raw_requests.delivery_fee_currency,
        raw_requests.express_delivery_fee_amount,
        raw_requests.express_delivery_fee_currency,
        raw_requests.auto_approved,
        raw_requests.note,
        raw_requests.is_manager_order,
        users.organization_id,
        request_approvals.was_request_fully_approved,
        request_approvals.was_request_partially_approved,
        request_approvals.was_request_fully_disapproved
    from raw_requests
        left join users
            on raw_requests.user_id = users.user_id
        left join request_approvals
            on raw_requests.id = request_approvals.order_id

),

organization_order_sequence as (

    select
        id as order_id,
        organization_id,
        decision_at,
        row_number() over (
            partition by organization_id
            order by decision_at
        ) as organization_approved_order_sequence,
        row_number() over (
            partition by user_id
            order by decision_at
        ) as user_approved_order_sequence
    from requests
    where
        was_request_partially_approved
        or was_request_fully_approved

),

organization_user_first_order_sequence as (

    select
        order_id,
        row_number() over (
            partition by organization_id
            order by decision_at
        ) as organization_user_first_order_sequence
    from organization_order_sequence
    where user_approved_order_sequence = 1

),

final as (

    select
        requests.id,
        requests.public_id,
        requests.status,
        requests.user_id,
        requests.created_by,
        requests.created_at,
        requests.decision_by,
        requests.decision_at,
        requests.updated_by,
        requests.updated_at,
        requests.delivery_address_id,
        addresses.country_code as delivery_address_country_code,
        addresses.country_name as delivery_address_country_name,
        addresses.region as delivery_address_region,
        addresses.is_core as delivery_address_is_core,
        requests.residence_address_id,
        requests.delivery_fee_amount,
        requests.delivery_fee_currency,
        requests.express_delivery_fee_amount,
        requests.express_delivery_fee_currency,
        requests.auto_approved,
        requests.note,
        requests.is_manager_order,
        requests.organization_id,
        requests.was_request_fully_approved,
        requests.was_request_partially_approved,
        requests.was_request_fully_disapproved,
        organization_order_sequence.organization_approved_order_sequence,
        organization_order_sequence.user_approved_order_sequence,
        organization_user_first_order_sequence.organization_user_first_order_sequence
    from requests
        left join organization_order_sequence
            on requests.id = organization_order_sequence.order_id
        left join organization_user_first_order_sequence
            on requests.id = organization_user_first_order_sequence.order_id
        left join addresses
            on requests.delivery_address_id = addresses.address_id

)

select *
from final
