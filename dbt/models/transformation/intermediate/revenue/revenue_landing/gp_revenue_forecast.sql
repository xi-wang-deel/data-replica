--gp_revenue_forecast.sql
{{ config(
    materialized = 'table',
    schema = 'revenue',
    tags = ['daily']
)
}}

with pricing as ( --Gets gp pricing
    select distinct
        p.currency,
        p.legal_entity_id,
        coalesce(pc.minimum_monthly_fee, p.minimum_monthly_fee) as minimum_monthly_fee,
        coalesce(bc.fee_starter, p.fee_starter) as fee_starter,
        coalesce(bc.fee_leaver, p.fee_leaver) as fee_leaver,
        coalesce(bc.platform_fee, p.platform_fee) as platform_fee,
        coalesce(bc.lower_bound_contracts_count, 0) as lower_bound_contracts_count,
        coalesce(bc.upper_bound_contracts_count, 999999) as upper_bound_contracts_count,
        coalesce(pc.effective_from, '2000-01-01') as effective_from,
        coalesce(pc.effective_to, '2999-01-01') as effective_to,
        p.is_new_pricing
    from {{ ref('int_gp_pricing') }} as p
        left join {{ ref('int_gp_pricing_changelogs') }} as pc
            on p.legal_entity_id = pc.legal_entity_id
        left join {{ ref('int_gp_pricing_breakpoint_changelogs') }} as bc
            on pc.unique_key = bc.int_gp_pricing_changelog_unique_key
),

cycles as ( --Gets cycles information
    select
        pp.unique_key,
        pp.contract_id,
        pp.payroll_legal_entity_id,
        pp.payroll_event_id,
        pp.employee_status,
        pp.payroll_event_type,
        pp.experience_type,
        pp.cycle_start_date,
        pp.cycle_end_date,
        pp.payroll_settings_name,
        row_number() over (partition by pp.payroll_event_id order by pp.cycle_start_date) as contract_number
    from {{ ref('int_payroll_processing') }} as pp
    where pp.experience_type = 'GP'
),

cycles_with_price as ( --Apply old and new pricing structure to the gp cycles
    select
        pp.*,
        row_number() over (partition by pp.unique_key order by gp.effective_from) as rn,
        case when gp.is_new_pricing = false then gp.platform_fee else 0 end as globalpayroll_monthly_fee,
        gp.fee_starter,
        gp.fee_leaver,
        gp.platform_fee,
        gp.currency,
        gp.is_new_pricing,
        gp.lower_bound_contracts_count,
        gp.upper_bound_contracts_count,
        gp.legal_entity_id,
        gp.minimum_monthly_fee
    from cycles as pp
        left join pricing as gp
            on
                pp.payroll_legal_entity_id = gp.legal_entity_id
                and date(pp.cycle_start_date) > gp.effective_from
                and date(pp.cycle_start_date) < gp.effective_to
                and pp.contract_number between gp.lower_bound_contracts_count and gp.upper_bound_contracts_count
),

number_employees_per_legal_entity as ( --Gets legal entity info (number of leavers/starters) needed for the pricing application
    select
        pp.payroll_legal_entity_id,
        pp.payroll_event_id,
        count(distinct pp.contract_id) as num_employees,
        count(
            distinct case when pp.employee_status in ('on leave', 'leaver', 'removed', 'terminated') then pp.contract_id
            end
        ) as num_leavers,
        count(
            distinct case when pp.employee_status = 'starter' then pp.contract_id
            end
        ) as num_starters
    from {{ ref('int_payroll_processing') }} as pp
    where
        pp.experience_type = 'GP'
        and pp.payroll_event_type = 'REGULAR'
        and date(pp.cycle_end_date) >= date_trunc('month', add_months(current_date, case when day(current_date) = 1 then -1 else 0 end)) -- on first of the month do previous month forecast
        and date(pp.cycle_end_date) <= last_day(add_months(current_date, case when day(current_date) = 1 then -1 else 0 end))
    group by 1, 2
),

paygroup_orgs as ( --Gets PYG migrated orgs
    select distinct
        organization_id,
        coalesce(tag_id in (1063, 2564, 2565, 2566, 1732), false) as is_pay_group
    from {{ ref('product_admin_tags') }}
    where
        organization_id is not null
        and tag_id in (1063, 2564, 2565, 2566, 1732)
),

sgp_insource_orgs as ( --Gets sgp insource orgs
    select distinct
        organization_id,
        tag_name
    from {{ ref('product_admin_tags') }}
    where
        organization_id is not null
        and tag_name = 'sgp insource'
),

cycles_with_price_and_fee_type as ( --Apply formula for minimum monthly fee and select right perimeter
    select
        date_trunc(month, pp.cycle_end_date) as month,
        pp.*,
        ne.num_starters,
        ne.num_leavers,
        ne.num_employees,
        i.invoice_id,
        i.status,
        i.issued_at,
        o.organization_id,
        o.has_paygroup_tag,
        t.is_pay_group,
        sgp.tag_name,
        coalesce(
            ((ne.num_starters * pp.fee_starter) + (ne.num_leavers * pp.fee_leaver) + (ne.num_employees * pp.platform_fee)) < pp.minimum_monthly_fee,
            false
        ) as is_minimum_monthly_fee
    from cycles_with_price as pp
        left join number_employees_per_legal_entity as ne
            on pp.payroll_legal_entity_id = ne.payroll_legal_entity_id and pp.payroll_event_id = ne.payroll_event_id
        left join {{ ref('stg_deel_public__gp_invoice_inputs') }} as gpi
            on pp.payroll_event_id = gpi.payroll_event_id
        left join {{ ref('stg_deel_public__invoice') }} as i
            on gpi.invoice_id = i.invoice_oid
        left join {{ ref('stg_deel_public__legal_entities') }} as le
            on pp.payroll_legal_entity_id = le.legal_entity_id
        left join {{ ref('base_organization') }} as o
            on le.organization_id = o.organization_id
        left join paygroup_orgs as t
            on o.organization_id = t.organization_id
        left join sgp_insource_orgs as sgp
            on o.organization_id = sgp.organization_id
    where
        pp.rn = 1
        and pp.payroll_event_type = 'REGULAR'
        and date(pp.cycle_end_date) >= date_trunc('month', add_months(current_date, case when day(current_date) = 1 then -1 else 0 end)) -- on first of the month do previous month forecast
        and date(pp.cycle_end_date) <= last_day(add_months(current_date, case when day(current_date) = 1 then -1 else 0 end))
        and pp.payroll_settings_name not ilike '%Payroll Connect%'
        and t.is_pay_group is null -- excluding PYG migrated orgs
        and sgp.tag_name is null -- excluding sgp insource orgs
),

minimum_fee_contribution as ( --Gets minimum fees
    select
        'minimum_fee' as fee_type,
        legal_entity_id,
        avg(minimum_monthly_fee) as minimum_monthly_fee
    from cycles_with_price_and_fee_type
    where is_minimum_monthly_fee = true
    group by all
),

regular_fee_contribution as ( --Gets regular fees
    select
        'regular_fee' as fee_type,
        contract_id,
        min(cycle_start_date) as cycle_start_date,
        max(cycle_end_date) as cycle_end_date,
        avg(globalpayroll_monthly_fee) as globalpayroll_monthly_fee
    from cycles_with_price_and_fee_type
    where is_minimum_monthly_fee = false
    group by all

),

minimum_fee_coefficient_application as ( --Application of revenue realization coefficients to minimum fees
    select
        date_trunc('month', add_months(current_date, case when day(current_date) = 1 then -1 else 0 end)) as month_to_forecast,
        date(current_date) as forecast_day,
        mf.fee_type,
        mf.legal_entity_id as unit_id,
        mf.minimum_monthly_fee * (c.avg_coeff_last_3_months - 0.030) as landing_forecast_amount_usd
    from minimum_fee_contribution as mf
        left join {{ ref('gp_revenue_realization_coefficients') }} as c
            on mf.fee_type = c.fee_type
),

regular_fee_coefficient_application as ( --Application of revenue realization coefficients to regular fees
    select
        date_trunc('month', add_months(current_date, case when day(current_date) = 1 then -1 else 0 end)) as month_to_forecast,
        date(current_date) as forecast_day,
        rf.fee_type,
        rf.contract_id as unit_id,
        rf.globalpayroll_monthly_fee * (c.avg_coeff_last_3_months - 0.030) as landing_forecast_amount_usd
    from regular_fee_contribution as rf
        left join {{ ref('gp_revenue_realization_coefficients') }} as c
            on rf.fee_type = c.fee_type
),

final as ( --Get final single worker contract forecast for regular fee/ single entity for minimum fee
    select
        month_to_forecast,
        forecast_day,
        fee_type,
        unit_id,
        landing_forecast_amount_usd
    from minimum_fee_coefficient_application

    union all

    select
        month_to_forecast,
        forecast_day,
        fee_type,
        unit_id,
        landing_forecast_amount_usd
    from regular_fee_coefficient_application
)

select
    *,
    {{ dbt_utils.generate_surrogate_key(['month_to_forecast', 'unit_id', 'fee_type', 'forecast_day']) }} as unique_key
from final
