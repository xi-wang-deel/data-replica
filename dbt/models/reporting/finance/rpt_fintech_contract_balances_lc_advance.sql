-- rpt_fintech_contract_balances_lc_advance.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'finance',
    tags = ['hourly']
) }}


with is_single_advance as (
    select
        transaction_id,
        amount_usd,
        count(*) over (partition by advance_id) = 1 as is_single_advance
    from {{ ref('int_contractor_balances') }}
    where transaction_subtype in ('lc_pair advance_out', 'lc_pair advance_in')
),

advance_in_out_logic as (
    select
        cb1.transaction_id,
        cb2.amount_usd,
        case
            when cb1.transaction_subtype = 'lc_pair advance_in' then cb1.transaction_id
            when cb2.transaction_subtype = 'lc_pair advance_in' then cb2.transaction_id
        end as lc_pair_advance_in,
        case
            when cb1.transaction_subtype = 'lc_pair advance_out' then cb1.transaction_id
            when cb2.transaction_subtype = 'lc_pair advance_out' then cb2.transaction_id
        end as lc_pair_advance_out
    from {{ ref('int_contractor_balances') }} as cb1
        inner join {{ ref('int_contractor_balances') }} as cb2
            on
                cb1.profile_id = cb2.profile_id
                and cb1.transaction_id = cb2.transaction_id - 1
    where
        cb1.transaction_subtype in ('lc_pair advance_in', 'lc_pair advance_out')
        and cb1.advance_id is null
        and cb2.transaction_subtype in ('lc_pair advance_in', 'lc_pair advance_out')
        and cb2.advance_id is null
)

select
    cb.transaction_id,
    cb.transaction_type,
    cb.transaction_subtype,
    cb.transaction_currency,
    cb.amount_local_currency,
    cb.amount_usd as amount_usd,
    isa.amount_usd as amount_single_advance,
    aiol.amount_usd as amount_in_out,
    isa.is_single_advance,
    aiol.lc_pair_advance_in,
    aiol.lc_pair_advance_out
from {{ ref('int_contractor_balances') }} as cb
    left join is_single_advance as isa
        on cb.transaction_id = isa.transaction_id
    left join advance_in_out_logic as aiol
        on cb.transaction_id = aiol.transaction_id
where
    cb.transaction_subtype in ('lc_pair advance_in', 'lc_pair advance_out')
