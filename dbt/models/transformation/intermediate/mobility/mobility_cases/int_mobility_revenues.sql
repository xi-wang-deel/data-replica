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
    select
        case_id,
        contract_oid
    from {{ ref('stg_deel_mobility__cases') }}
),

contracts as (
    select * from {{ ref('stg_deel_public__contract') }}
),

final as (
    select
        r.* exclude contract_id,
        coalesce(r.contract_id, c.contract_id) as contract_id,
        coalesce(c.contract_type, 'no-contract') as contract_type,
        coalesce(c.contract_type_main, 'no-contract') as contract_type_main,
        iff(c.contract_id is null, true, false) as is_revenue_without_contract,
        case
            when r.revenue_stream_id = 38 or contains(r.case_type_name, 'eor') or c.contract_type_main = 'eor' then 'eor'
            else 'standalone'
        end as standalone_eor_revenue

    from revenues as r
        left join cases as ca -- required because revenue only contains contract_id for eor
            on r.case_id = ca.case_id
        left join contracts as c
            on ca.contract_oid = c.contract_oid
)

select * from final
