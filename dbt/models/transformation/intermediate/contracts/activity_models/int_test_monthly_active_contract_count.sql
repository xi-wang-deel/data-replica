-- int_test_monthly_active_contract_count

-- Note that this is a temporary model and will be dropped after the the investigation are completed.
{{ config(
    materialized = 'table',
    schema = 'contracts',
    unique_key = 'unique_key',
    tags = ['daily']
) }}

with count_int_model as (
    select
        date_trunc('month', date) as month,
        'int' as type,
        contract_type_main,
        count(distinct contract_id) as active_contract_count
    from {{ ref('int_contract_activity_daily') }}
    where is_active_on_date = true
    group by all
),

count_mart_model as (
    select
        date_trunc('month', date) as month,
        'mart' as type,
        contract_type_main,
        count(distinct contract_id) as active_contract_count
    from {{ ref('fact_contracts_activity') }}
    where is_active_on_date = true
    group by all
),

union_all as (
    select *
    from count_int_model
    union all
    select *
    from count_mart_model
)

select
    {{ dbt_utils.generate_surrogate_key(['contract_type_main', 'month', 'type']) }} as unique_key,
    *
from union_all
