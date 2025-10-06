-- int_deel_it_user_laptop_contract_status

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with contracts as (

    select
        latest_assignment_user_id as user_id,
        pending_on,
        billing_end_date
    from {{ ref('int_deel_it_rental_contracts') }}
    where product_category = 'laptop'

    union all

    select
        contract_to_user.user_id,
        purchases.pending_on,
        null as billing_end_date
    from {{ ref('int_deel_it_purchase_contracts') }} as purchases
        inner join {{ ref('int_deel_it_contracts_to_users') }} as contract_to_user
            on purchases.contract_id = contract_to_user.contract_id
    where purchases.product_category = 'laptop'

),

contract_statuses as (

    select
        user_id,
        min(pending_on) as first_laptop_booked,
        max(billing_end_date) as _last_laptop_contract_ended,
        sum(
            case
                when billing_end_date is null
                    then 1
                else 0
            end
        ) as unended_contract_count
    from contracts
    group by user_id

),

final as (

    select
        user_id,
        first_laptop_booked,
        case
            when unended_contract_count > 0
                then null
            else _last_laptop_contract_ended
        end as last_laptop_contract_ended
    from contract_statuses
    -- Remove rows where user_id is as not used downstream
    where user_id is not null

)

select *
from final
