-- int_deel_it_contract_statuses

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with rental_contract_statuses as (

    select
        contract_id,
        status as contract_status,
        row_number() over (
            partition by contract_id
            order by created_at desc
        ) as idx_contract_desc
    from {{ ref('stg_deel_it_public__rental_contracts') }}

),

purchase_contract_statuses as (

    select
        contract_id,
        status as contract_status
    from {{ ref('stg_deel_it_public__purchase_contracts') }}

),

statuses as (

    select
        contract_id,
        contract_status
    from rental_contract_statuses
    where idx_contract_desc = 1

    union all

    select
        contract_id,
        contract_status
    from purchase_contract_statuses

)

select * from statuses
