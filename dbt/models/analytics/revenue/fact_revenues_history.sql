{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["revenue"]
) }}


-- TODO: We could use a loop to simplify the unions
with revenue_union as (
    select
        transaction_id as ref_id,
        invoice_id,
        null as contract_id,
        1 as revenue_stream_id,
        profile_id::int as profile_id,
        team_id, 
        created_at::date as revenue_date,
        'advance_fee' as type,
        currency,
        amount_usd as revenue_in_usd,
        valid_from,
        stop_date
    from {{ ref('rev_advance_fee') }}
    
    union all
    select 
        transaction_id, 
        null as invoice_id,
        null as contract_id,
        case type
            when 'Deel Inc. - New Card Fee' then 4
            when 'Deel Inc. - Card Delivery Fee' then 2
        end as revenue_stream_id,
        profile_id, 
        team_id, 
        created_at::date as revenue_date,
        type,
        currency,
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_deel_cards_fee') }}
    
    union all
    select 
        transaction_id,
        null as invoice_id,
        null as contract_id,
        3 as revenue_stream_id,
        profile_id, 
        team_id, 
        created_at::date as revenue_date,
        'card_interchange' as type,
        currency, 
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_deel_cards_interchange') }}

    union all
    select 
        transaction_id,
        invoice_id,
        null as contract_id,
        6 as revenue_stream_id, 
        profile_id, 
        team_id, 
        created_at::date as revenue_date,
        'dlocal' as type,
        currency,
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_dlocal') }}

    union all
    select 
        transaction_id, 
        invoice_id,
        null as contract_id,
        case revenue_stream_type
            when 'dpa_agreement' then 7
            when 'equipment' then 11
        end as revenue_stream_id, 
        profile_id, 
        team_id, 
        created_at::date as revenue_date,
        revenue_stream_type as type,
        currency, 
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_contractual_rev') }}

    union all
    select 
        transaction_id, 
        invoice_id,
        null as contract_id,
        8 as revenue_stream_id, 
        profile_id, 
        team_id, 
        created_at::date as revenue_date,
        'early_pay_out' as type,
        currency,
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_early_pay_out') }}

    union all
    select 
        transaction_id,
        invoice_id,
        contract_id,
        9 as revenue_stream_id, 
        profile_id, 
        team_id,
        created_at::date as revenue_date,
        'eor' as type,
        currency, 
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_eor_revenues') }}

    union all
    select 
        transaction_id, 
        invoice_id,
        contract_id,
        10 as revenue_stream_id, 
        profile_id, 
        team_id, 
        created_at::date as revenue_date,
        hr_type as type,
        currency, 
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_eor_revenue_grid') }}
    
    union all
    select 
        transaction_id,
        invoice_id,
        null as contract_id,
        12 as revenue_stream_id, 
        profile_id, 
        team_id, 
        created_at::date as revenue_date,
        'fx_advance_fee' as type,
        currency, 
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_fx_advance_fee') }}

    union all
    select 
        transaction_id, 
        null as invoice_id,
        null as contract_id,
        case revenue_type 
            when 'deel_card' then 13
            when 'expenditure' then 14
        end as revenue_stream_id, 
        profile_id, 
        team_id, 
        created_at::date as revenue_date,
        revenue_type as type,
        currency, 
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_fx_deel_card') }}
    
    union all
    select 
        transaction_id, 
        invoice_id,
        null as contract_id,
        15 as revenue_stream_id, 
        profile_id, 
        team_id, 
        paid_at::date as revenue_date,
        'fx_deel_crypto' as type,
        currency, 
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_fx_deel_crypto') }}

    union all
    select 
        transaction_id, 
        invoice_id,
        null as contract_id,
        16 as revenue_stream_id, 
        profile_id, 
        team_id, 
        paid_at::date as revenue_date,
        'fx_pay_in_spread' as type,
        currency,
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_fx_pay_in_spread') }}

    union all
    select 
        transaction_id, 
        invoice_id,
        null as contract_id,
        case payment_type
            when 'fx_spread' then 17 
            when 'exchange_fixed' then 23
            when 'exchange_variable' then 24
            when 'provider_fixed' then 25
            when 'provider_variable' then 26
        end as revenue_stream_id, 
        profile_id,
        team_id, 
        paid_at::date as revenue_date,
        payment_type as type, 
        currency,
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_fx_pay_out') }}

    union all
    select 
        transaction_id,
        invoice_id,
        null as contract_id,
        case provider_type 
            when 'Fixed' then 18 
            when 'Variable' then 19
        end as revenue_stream_id, 
        profile_id,
        team_id,
        paid_at::date as revenue_date,
        provider_type as type,
        currency, 
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_pay_in_provider') }}

    union all
    select 
        transaction_id, 
        invoice_id,
        null as contract_id,
        20 as revenue_stream_id, 
        profile_id,
        team_id,
        paid_at::date as revenue_date,
        'payment_fees' as type,
        currency,
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_payment_fees') }}

    union all
    select 
        transaction_id, 
        invoice_id,
        null as contract_id,
        case payment_method
            when 'payoneer' then 21
            when 'payoneer_bank_transfer' then 22
            when 'pay_pal' then 27
        end as revenue_stream_id,
        profile_id, 
        team_id,
        paid_at::date as revenue_date,
        payment_method as type,
        currency,
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_third_party_transactions') }}

    union all
    select 
        transaction_id, 
        invoice_id,
        real_contract_id as contract_id,
        iff(team_name like '%Deel Shield%' or team_id in (28804, 110111, 110113, 110116, 110293, 110447, 112149, 112592) or is_deel_shield = true, 5, iff(saas_type = 'deel_premium', 34, 28)) as revenue_stream_id,
        profile_id,
        team_id,
        paid_at::date as revenue_date,
        saas_type,
        currency,
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_saas_fees_and_premium') }}
    
    union all
    select 
        transaction_id, 
        invoice_id,
        null as contract_id,
        iff(team_name like '%Deel Shield%' or team_id in (28804, 110111, 110113, 110116, 110293, 110447, 112149, 112592) or is_deel_shield = true, 5, 29) as revenue_stream_id,
        profile_id, 
        team_id, 
        paid_at::date as revenue_date,
        'service_fees' as type,
        currency,
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_service_fees') }}

    union all
    select 
        transaction_id,
        invoice_id,
        null as contract_id,
        30 as revenue_stream_id,
        profile_id,
        team_id, 
        paid_at::date as revenue_date,
        'transferwise_fee' as type,
        currency,
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_transferwise_fee') }}

    union all
    select 
        transaction_id,
        invoice_id,
        null as contract_id,
        31 as revenue_stream_id,
        profile_id,
        team_id,
        paid_at::date as revenue_date,
        'transferwise' as type,
        currency,
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_transferwise_revenue') }}
),

final as (
    select
        {{ dbt_utils.surrogate_key(['ru.ref_id', 'ru.invoice_id', 'ru.contract_id', 'ru.revenue_stream_id', 'ifNull(ru.team_id, t.team_id)', 'ru.type']) }} as revenue_id,
        ru.revenue_stream_id,
        ru.ref_id,
        ru.invoice_id,
        ru.contract_id,
        ifnull(ru.team_id, t.team_id) as team_id,
        ru.profile_id::int as profile_id,
        case
            when ru.revenue_stream_id = 5 and te.team_id = 28804 then 7594
            when ru.revenue_stream_id = 5 and te.team_id = 110111 then 25710
            when ru.revenue_stream_id = 5 and te.team_id = 110113 then 25022
            when ru.revenue_stream_id = 5 and te.team_id = 110116 then 3562
            when ru.revenue_stream_id = 5 and te.team_id = 110293 then 9644
            when ru.revenue_stream_id = 5 and te.team_id = 110447 then 28893
            when ru.revenue_stream_id = 5 and te.team_id = 112149 then 5123
            when ru.revenue_stream_id = 5 and te.team_id = 112592 then 26627
            else te.organization_id
        end as organization_id,
        ru.type,
        ru.revenue_date,
        p.created_at as profile_created_date,
        ru.revenue_in_usd / iff(ru.team_id is not null, 1, ifnull(t.team_count, 1)) as revenue_in_usd,
        ru.valid_from,
        ru.stop_date
    from
        revenue_union ru
        left join {{ ref('base_team_profile_mapping') }} t
            on t.profile_id = ru.profile_id
            and ru.team_id is null
        left join {{ active_snapshot('teams_snapshot') }} te
            on te.team_id = ifnull(ru.team_id, t.team_id)
        left join {{ active_snapshot('profile_snapshot') }} p
            on p.profile_id = ru.profile_id
    where
        ru.revenue_date <= current_date()
)


select
    revenue_id,
    revenue_stream_id,
    ref_id,
    invoice_id,
    contract_id,
    team_id,
    profile_id,
    organization_id,
    type,
    revenue_date,
    profile_created_date,
    revenue_in_usd,
    valid_from,
    stop_date
from
    final
where
    stop_date is null

union all
select
    revenue_id,
    revenue_stream_id,
    ref_id,
    invoice_id,
    contract_id,
    team_id,
    profile_id,
    organization_id,
    type,
    revenue_date,
    profile_created_date,
    revenue_in_usd,
    max(valid_from) as valid_from,
    min(stop_date) as stop_date
from
    final
where
    stop_date is not null
group by
    1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12
