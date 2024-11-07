-- int_sales_crediting_arr
{{ config(
    materialized = 'table',
    schema = 'sales',
    tags = 'hourly'
) }}



with audits as (
    select * exclude (comp_split_proportion, split_credit_rank)
    from {{ ref('int_sales_crediting_arr_audits') }}
),

credit_logic as (
    select * exclude (current_date_crediting_date)
    from {{ ref('int_sales_crediting_arr_pre_audit') }}
    where uid not in (select uid from audits)
),

final as (
    select * from audits

    union all

    select * from credit_logic
)

select * from final
