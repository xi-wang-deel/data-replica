-- int_mobility_revenues

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    unique_key = 'unique_key',
    tags = ['daily', 'mobility']
  )
}}

with revenues as (
    select * from {{ ref('rev_mobility') }}
    where revenue_in_usd > 0
),

cases as (
    select distinct
        case_id,
        contract_id
    from {{ ref('int_mobility_cases') }}
),

contracts as (
    select * from {{ ref('int_contracts') }}
),

final as (
    select
        r.*,
        coalesce(c.contract_type, 'no-contract') as contract_type,
        coalesce(c.contract_type_main, 'no-contract') as contract_type_main,
        iff(c.contract_id is null, true, false) as is_revenue_without_contract,
        case
            when contains(r.case_type_name, 'eor') or c.contract_type_main = 'eor' then 'eor'
            else 'standalone'
        end as standalone_eor_revenue

    from revenues as r
        left join cases as ca -- required because revenue only contains contract_id for eor
            on r.case_id = ca.case_id
        left join contracts as c
            on ca.contract_id = c.contract_id
)

select * from final
