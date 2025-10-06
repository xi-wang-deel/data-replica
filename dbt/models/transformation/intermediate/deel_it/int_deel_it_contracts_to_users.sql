-- int_deel_it_contracts_to_users

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_assignments as (

    select
        id,
        contract_id,
        user_id,
        created_at,
        row_number() over (
            partition by contract_id
            order by created_at desc
        ) as idx_contract_assignments_desc
    from {{ ref('stg_deel_it_public__assignments') }}
    where
        status != 'cancelled'
        and contract_id is not null

),

latest_assignments as (

    select
        id,
        contract_id,
        user_id
    from raw_assignments
    where idx_contract_assignments_desc = 1

),

raw_contracts as (

    select
        id,
        created_date
    from {{ ref('stg_deel_it_public__contracts') }}

),

contracts_to_users as (

    select
        latest_assignments.contract_id,
        latest_assignments.user_id,
        raw_contracts.created_date,
        row_number() over (
            partition by latest_assignments.user_id
            order by raw_contracts.created_date asc
        ) as idx_contract_users
    from latest_assignments
        left join raw_contracts on
            latest_assignments.contract_id = raw_contracts.id

),

variants as (

    select
        id as variant_id,
        product_category
    from {{ ref('int_deel_it_variants') }}

),

purchases as (

    select
        id as purchase_contract_id,
        contract_id,
        variant_id
    from {{ ref('int_deel_it_purchase_contracts') }}

),

rentals as (

    select
        id as rental_contract_id,
        contract_id,
        variant_id
    from {{ ref('int_deel_it_rental_contracts') }}
    where is_main = true

),

first_contract_date as (

    select
        user_id,
        created_date as first_contract_date
    from contracts_to_users
    where idx_contract_users = 1

),

final as (

    select
        contracts_to_users.contract_id,
        contracts_to_users.user_id,
        contracts_to_users.created_date,
        contracts_to_users.idx_contract_users,
        first_contract_date.first_contract_date,
        variants.product_category
    from contracts_to_users
        left join first_contract_date
            on
                contracts_to_users.user_id = first_contract_date.user_id
        left join rentals
            on contracts_to_users.contract_id = rentals.contract_id
        left join purchases
            on contracts_to_users.contract_id = purchases.contract_id
        left join variants
            on variants.variant_id = coalesce(rentals.variant_id, purchases.variant_id)

)

select *
from final
