-- int_gp_pricing_breakpoint_changelogs.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['daily']
  )
}}

with int_gp_pricing_changelogs as (
    select
        unique_key as int_gp_pricing_changelog_unique_key,
        currency,
        legal_entity_id,
        pricing_order,
        effective_from,
        effective_to,
        breakpoint
    from {{ ref('int_gp_pricing_changelogs') }}
),

flatten_breakpoints as (
    select
        pc.int_gp_pricing_changelog_unique_key,
        lf.value:contractsCount::string as contracts_count,
        to_number(lf.value:fee, 8, 2) as platform_fee,
        coalesce(to_number(lf.value:feeLeaver, 8, 2), to_number(lf.value:fee, 8, 2)) as fee_leaver, --if feeLeaver is null, the value will be the same as fee
        coalesce(to_number(lf.value:feeStarter, 8, 2), to_number(lf.value:fee, 8, 2)) as fee_starter, --if feeStarter is null, the value will be the same as fee
        lf.seq as flatten_sequence,
        lf.index + 1 as breakpoint_sequence
    from int_gp_pricing_changelogs as pc,
        lateral flatten(input => pc.breakpoint) as lf
    where lf.value is not null
),

gp_pricing_breakpoint as (
    -- same logic applied to breakpoints in int_gp_pricing.sql
    select
        pc.int_gp_pricing_changelog_unique_key,
        pc.legal_entity_id,
        pc.pricing_order,
        pc.effective_from,
        pc.effective_to,
        fb.flatten_sequence,
        fb.breakpoint_sequence,
        (lead(fb.contracts_count) over (partition by fb.int_gp_pricing_changelog_unique_key, fb.flatten_sequence order by fb.breakpoint_sequence))
            as lead_contracts_count,
        (
            lag(fb.contracts_count) over (partition by fb.int_gp_pricing_changelog_unique_key, fb.flatten_sequence order by fb.breakpoint_sequence)
        )::int as lag_contracts_count,
        case
        -- if lead_contracts_count is null then it is the last breakpoint and all contracts from lower_bound_contracts_count to infinite follow the fees in the last breakpoint
            when lead_contracts_count is not null then fb.contracts_count
            else '999999'
        end as upper_bound_contracts_count,
        case
            when fb.breakpoint_sequence = 1 then '0' --starting the contract range from zero for 1st breakpoint
            else (lag_contracts_count + 1)::string   --from 2nd breakpoint, the lower bound will be last value + 1
        end as lower_bound_contracts_count,
        fb.fee_starter,
        fb.fee_leaver,
        fb.platform_fee
    from int_gp_pricing_changelogs as pc
        inner join flatten_breakpoints as fb
            on pc.int_gp_pricing_changelog_unique_key = fb.int_gp_pricing_changelog_unique_key
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['c.int_gp_pricing_changelog_unique_key', 'b.breakpoint_sequence']) }} as unique_key,
        c.int_gp_pricing_changelog_unique_key,
        c.legal_entity_id,

        -- Strings
        c.currency,
        c.pricing_order,
        b.lower_bound_contracts_count,
        b.upper_bound_contracts_count,

        -- Numerics
        b.breakpoint_sequence,
        b.platform_fee,
        b.fee_starter,
        b.fee_leaver,

        -- Booleans
        -- Dates
        c.effective_from,
        c.effective_to

        -- Timestamps

    from int_gp_pricing_changelogs as c
        left join gp_pricing_breakpoint as b
            on c.int_gp_pricing_changelog_unique_key = b.int_gp_pricing_changelog_unique_key
)

select *
from final
