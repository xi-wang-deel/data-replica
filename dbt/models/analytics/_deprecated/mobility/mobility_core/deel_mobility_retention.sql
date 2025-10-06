-- deel_mobility_retention.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'unique_key',
    enabled = false,
    tags = ['hourly']
  )
}}

with mobility_contracts as (
    select distinct contract_id
    from
        {{ ref('fact_eor_revenues') }}
    where
        mobility_revenue > 0
),

churn as (
    select
        coalesce(v.contract_id is not null, false) as is_mobility,
        c.contract_first_month,
        c.analysed_month,
        c.is_contract_churn_final,
        c.contract_id
    from
        {{ ref('churn_and_retention') }} as c
        left join mobility_contracts as v
            on c.contract_id = v.contract_id
    where
        c.contract_first_month > '2022-03-01'
    and
        c.contract_type = 'eor'
),

number_contracts as (
    select
        contract_first_month,
        is_mobility,
        count(distinct contract_id) as number_contracts
    from
        churn
    group by
        1,2
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['c.analysed_month', 'c.contract_first_month', 'c.is_mobility']) }} as unique_key,
        c.contract_first_month,
        c.analysed_month,
        c.is_mobility,
        nc.number_contracts,
        datediff('month', c.contract_first_month, c.analysed_month) as number_months,
        count(distinct case when c.is_contract_churn_final = false or c.is_contract_churn_final is null then c.contract_id end) as number_active_contracts,
        number_active_contracts / nc.number_contracts as active_percentage
    from
        churn as c
        left join number_contracts as nc
            on c.contract_first_month = nc.contract_first_month
                and c.is_mobility = nc.is_mobility
    group by
        1,2,3,4,5,6
)

select *
from
    final