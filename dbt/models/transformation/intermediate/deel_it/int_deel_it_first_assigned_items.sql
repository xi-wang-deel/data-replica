-- int_deel_it_first_assigned_items

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        id,
        rental_contract_id,
        item_id
    from {{ ref('int_deel_it_assignments') }}
    where item_assignment_sequence = 1
    --Removes items that are not assigned to a rental contract
    --As in both downstream models we only consider rental contracts with a rental contract id
    and rental_contract_id is not null

)

select *
from final
