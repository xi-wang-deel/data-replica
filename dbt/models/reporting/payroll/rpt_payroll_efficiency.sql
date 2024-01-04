-- rpt_payroll_efficiency.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['bi_daily']
) }}

with dim_date as (
    select distinct date_trunc(month, date) as date_month
    from
        {{ ref('dim_date') }}
    where
        date >= '2023-01-01'
        and date <= current_date()
),

prms as (
    select *
    from {{ ref('int_deel_employees') }}
    where
        start_date is not null
        and is_prm = true
),

prm_spine as (
    select
        d.date_month,
        count(distinct e.deel_work_email) as count_prms -- assumption deel_work_email unique per deeler
    from dim_date as d
        inner join prms as e
            on
                d.date_month between e.start_date and coalesce(e.end_date, current_date())
    group by all
),

active_contracts as (
    select
        date_trunc(month, date) as activity_month,
        -- coalesce(employment_country, country) as country,
        count(distinct case when contract_type_main = 'gp' then contract_id end) as count_gp_active_contracts,
        count(distinct case when contract_type_main = 'eor' then contract_id end) as count_eor_active_contracts,
        count(distinct case when contract_type_main = 'peo' then contract_id end) as count_peo_active_contracts
    from {{ ref('fact_contracts_activity') }}
    where
        contract_type_main in ('gp', 'eor', 'peo')
    group by all
),

final as (
    select
        d.date_month,
        prm_spine.count_prms,
        ac.count_gp_active_contracts,
        ac.count_eor_active_contracts
    from dim_date as d
        left join prm_spine
            on d.date_month = prm_spine.date_month
        left join active_contracts as ac
            on d.date_month = ac.activity_month
)

select *
from final
