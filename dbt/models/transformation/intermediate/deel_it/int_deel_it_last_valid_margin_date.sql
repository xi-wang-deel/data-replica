-- int_deel_it_last_valid_margin_date

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with valid_contract_counts as (

    select
        reporting_date,
        count(distinct contract_id) as count_contracts,
        count(distinct case when cogs_usd_procurement_amount is not null then contract_id end) as count_valid_contracts
    from {{ ref('int_deel_it_contributions_from_equipment') }}
    group by reporting_date

),

valid_contract_rates as (

    select
        reporting_date,
        case
            when count_contracts = 0 then 1.0
            else (count_valid_contracts / count_contracts)
        end as frac_valid_contracts
    from valid_contract_counts

),

last_valid_contract_date as (

    select min(reporting_date) as last_valid_date
    from valid_contract_rates
    where
        frac_valid_contracts < 0.5
        and reporting_date > dateadd('day', -7, current_date())

)

select coalesce(last_valid_date, dateadd('day', -1, current_date())) as last_valid_date from last_valid_contract_date
