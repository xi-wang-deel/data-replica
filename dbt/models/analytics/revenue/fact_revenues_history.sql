{{ config(
    materialized = "incremental",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["revenue"],
    unique_key = "revenue_id"
) }}

-- Get max valid date
{% if is_incremental() %}
    {% call statement('max_valid_date', fetch_result=True) %}
        select max(valid_from) from {{ this }}
    {% endcall %}

    {% set current_valid = load_result('max_valid_date')['data'][0][0] %}

    {{ log("Processing records greater than: " ~ current_valid, true) }}
{% endif %}


-- TODO: We could use a loop to simplify the unions
with revenue_union as (
    select
        transaction_id as ref_id,
        invoice_id,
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
    {% if is_incremental() %}
        where valid_from > '{{ current_valid }}'
    {% endif %}
    
    union all
    select 
        transaction_id, 
        null as invoice_id,
        case type
            when 'Deel Inc. - New Card Fee' then 4
            when 'Deel Inc. - Card Delivery Fee' then 2
        end as revenue_stream_id,
        profile_id, 
        team_id, 
        created_at::date, 
        type,
        currency,
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_deel_cards_fee') }}
    {% if is_incremental() %}
        where valid_from > '{{ current_valid }}'
    {% endif %}
    
    union all
    select 
        transaction_id,
        null as invoice_id, 
        3 as revenue_stream_id,
        profile_id, 
        team_id, 
        created_at::date, 
        'card_interchange' as type,
        currency, 
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_deel_cards_interchange') }}
    {% if is_incremental() %}
        where valid_from > '{{ current_valid }}'
    {% endif %}

    union all
    select 
        transaction_id,
        invoice_id,
        6 as revenue_stream_id, 
        profile_id, 
        team_id, 
        created_at::date, 
        'dlocal' as type,
        currency,
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_dlocal') }}
    {% if is_incremental() %}
        where valid_from > '{{ current_valid }}'
    {% endif %}

    union all
    select 
        transaction_id, 
        invoice_id,
        case revenue_stream_type
            when 'dpa_agreement' then 7
            when 'equipment' then 11
        end as revenue_stream_id, 
        profile_id, 
        team_id, 
        created_at::date, 
        revenue_stream_type as type,
        currency, 
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_contractual_rev') }}
    {% if is_incremental() %}
        where valid_from > '{{ current_valid }}'
    {% endif %}

    union all
    select 
        transaction_id, 
        invoice_id, 
        8 as revenue_stream_id, 
        profile_id, 
        team_id, 
        created_at::date, 
        'early_pay_out' as type,
        currency,
        amount_usd,
        valid_from,
        stop_date
    from {{ref('rev_early_pay_out')}}
    {% if is_incremental() %}
        where valid_from > '{{ current_valid }}'
    {% endif %}

    union all
    select 
        transaction_id,
        invoice_id, 
        9 as revenue_stream_id, 
        profile_id, 
        team_id,
        created_at::date, 
        'eor' as type,
        currency, 
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_eor_revenues') }} r
    {% if is_incremental() %}
        where exists (select 1 from {{ ref('rev_eor_revenues') }} i where valid_from > '{{ current_valid }}' and r.invoice_id = i.invoice_id)
    {% endif %}

    union all
    select 
        transaction_id, 
        invoice_id, 
        10 as revenue_stream_id, 
        profile_id, 
        team_id, 
        created_at::date, 
        hr_type as type,
        currency, 
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_eor_revenue_grid') }}
    {% if is_incremental() %}
        where valid_from > '{{ current_valid }}'
    {% endif %}
    
    union all
    select 
        transaction_id,
        invoice_id, 
        12 as revenue_stream_id, 
        profile_id, 
        team_id, 
        created_at::date, 
        'fx_advance_fee' as type,
        currency, 
        amount_usd,
        valid_from,
        stop_date
    from {{ref('rev_fx_advance_fee')}}
    {% if is_incremental() %}
        where valid_from > '{{ current_valid }}'
    {% endif %}

    union all
    select 
        transaction_id, 
        null as invoice_id,
        case revenue_type 
            when 'deel_card' then 13
            when 'expenditure' then 14
        end as revenue_stream_id, 
        profile_id, 
        team_id, 
        created_at::date, 
        revenue_type as type,
        currency, 
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_fx_deel_card') }}
    {% if is_incremental() %}
        where valid_from > '{{ current_valid }}'
    {% endif %}
    
    union all
    select 
        transaction_id, 
        invoice_id, 
        15 as revenue_stream_id, 
        profile_id, 
        team_id, 
        paid_at::date, 
        'fx_deel_crypto' as type,
        currency, 
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_fx_deel_crypto') }}
    {% if is_incremental() %}
        where valid_from > '{{ current_valid }}'
    {% endif %}

    union all
    select 
        transaction_id, 
        invoice_id, 
        16 as revenue_stream_id, 
        profile_id, 
        team_id, 
        paid_at::date, 
        'fx_pay_in_spread' as type,
        currency,
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_fx_pay_in_spread') }}
    {% if is_incremental() %}
        where valid_from > '{{ current_valid }}'
    {% endif %}

    union all
    select 
        transaction_id, 
        invoice_id, 
        case payment_type
            when 'fx_spread' then 17 
            when 'exchange_fixed' then 23
            when 'exchange_variable' then 24
            when 'provider_fixed' then 25
            when 'provider_variable' then 26
        end as revenue_stream_id, 
        profile_id,
        team_id, 
        paid_at::date,
        payment_type as type, 
        currency,
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_fx_pay_out') }}
    {% if is_incremental() %}
        where valid_from > '{{ current_valid }}'
    {% endif %}

    union all
    select 
        transaction_id,
        invoice_id, 
        case provider_type 
            when 'Fixed' then 18 
            when 'Variable' then 19
        end as revenue_stream_id, 
        profile_id,
        team_id,
        paid_at::date,
        provider_type as type,
        currency, 
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_pay_in_provider') }}
    {% if is_incremental() %}
        where valid_from > '{{ current_valid }}'
    {% endif %}

    union all
    select 
        transaction_id, 
        invoice_id, 
        20 as revenue_stream_id, 
        profile_id,
        team_id,
        paid_at::date,
        'payment_fees' as type,
        currency,
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_payment_fees') }}
    {% if is_incremental() %}
        where valid_from > '{{ current_valid }}'
    {% endif %}

    union all
    select 
        transaction_id, 
        invoice_id,
        case payment_method
            when 'payoneer' then 21
            when 'payoneer_bank_transfer' then 22
            when 'pay_pal' then 27
        end as revenue_stream_id,
        profile_id, 
        team_id,
        paid_at::date,
        payment_method as type,
        currency,
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_third_party_transactions') }}
    {% if is_incremental() %}
        where valid_from > '{{ current_valid }}'
    {% endif %}

    union all
    select 
        transaction_id, 
        invoice_id,
        iff(team_name like '%Deel Shield%' or is_deel_shield = true, 5, 28) as revenue_stream_id,
        profile_id,
        team_id,
        paid_at::date,
        'saas_fees' as type,
        currency,
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_saas_fees') }}
    {% if is_incremental() %}
        where valid_from > '{{ current_valid }}'
    {% endif %}
    
    union all
    select 
        transaction_id, 
        invoice_id,
        iff(team_name like '%Deel Shield%' or is_deel_shield = true, 5, 29) as revenue_stream_id,
        profile_id, 
        team_id, 
        paid_at::date, 
        'service_fees' as type,
        currency,
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_service_fees') }}
    {% if is_incremental() %}
        where valid_from > '{{ current_valid }}'
    {% endif %}

    union all
    select 
        transaction_id,
        invoice_id,
        30 as revenue_stream_id,
        profile_id,
        team_id, 
        paid_at::date,
        'transferwise_fee' as type,
        currency,
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_transferwise_fee') }}
    {% if is_incremental() %}
        where valid_from > '{{ current_valid }}'
    {% endif %}

    union all
    select 
        transaction_id,
        invoice_id,
        31 as revenue_stream_id,
        profile_id,
        team_id,
        paid_at::date,
        'transferwise' as type,
        currency,
        amount_usd,
        valid_from,
        stop_date
    from {{ ref('rev_transferwise_revenue') }}
    {% if is_incremental() %}
        where valid_from > '{{ current_valid }}'
    {% endif %}
),

final as(
    select
        {{ dbt_utils.surrogate_key(['ru.ref_id', 'ru.invoice_id', 'ru.revenue_stream_id', 'ifNull(ru.team_id, t.team_id)', 'ru.type', 'ru.stop_date']) }} as revenue_id,
        ru.revenue_stream_id,
        ru.ref_id,
        ru.invoice_id,
        ifNull(ru.team_id, t.team_id) as team_id,
        ru.profile_id::int as profile_id,
        te.organization_id,
        ru.type,
        ru.revenue_date,
        org.created_date as organization_created_date,
        p.created_at as profile_created_date,
        ru.revenue_in_usd / iff(ru.team_id is not null, 1, ifNull(t.team_count, 1)) as revenue_in_usd,
        ru.valid_from,
        ru.stop_date
    from
        revenue_union ru
        left join {{ ref('base_team_profile_mapping') }} t
            on t.profile_id = ru.profile_id
            and ru.team_id is null
        left join {{ active_snapshot('teams_snapshot') }} te
            on te.team_id = ifNull(ru.team_id, t.team_id)
        left join {{ ref('dim_organization') }} org 
            on org.organization_id = te.organization_id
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
    team_id,
    profile_id,
    organization_id,
    type,
    revenue_date,
    organization_created_date,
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
    team_id,
    profile_id,
    organization_id,
    type,
    revenue_date,
    organization_created_date,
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
