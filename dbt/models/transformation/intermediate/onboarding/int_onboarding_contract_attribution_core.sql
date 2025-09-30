-- int_onboarding_contract_attribution_core.sql

{{
  config(
    materialized = 'table',
    schema = 'onboarding',
    tags = ['bi_daily']
  )
}}

with

core_success_plans as (
    select
        *,
        -- For Core success plans:
        -- * The attribution window begins on the 1st day of the month of the Created Date
        -- * The attribution window ends 4 months after the 1st day of the month of the Closed Date
        date_trunc(
            month,
            created_date
        ) as attribution_window_beginning,
        dateadd(
            month,
            4,
            date_trunc(
                month,
                closed_date
            )
        ) as attribution_window_end

    from {{ ref('int_gainsight_success_plan_by_product') }}

    where primary_product_code in ('eor', 'ic', 'cor')
),

core_contracts_enhanced as (
    select
        contract_id,
        organization_id,
        client_legal_entity_id,
        hris_profile_id,
        primary_product_code,
        contract_type,
        contract_country as country,
        status,
        first_revenue_date,

        -- For Core contracts we take the mininum date among
        -- Activated Date, Start Date, First Revenue Date, First Payment Date
        -- (any of these dates indicate that the contract is active)
        least_ignore_nulls(
            activated_at::date,
            start_date::date,
            first_revenue_date::date,
            first_payment_at::date
        ) as contract_attribution_date

    from
        {{ ref('int_contracts') }}

    where primary_product_code in ('eor', 'ic', 'cor')
),

-- Retrieve relevant line items (Core products)
core_opportunities as (
    select
        a.organization_id,
        isoli.opportunity_id,
        isoli.primary_product_code,
        iso.opportunity_won_date,
        isoli.order_form_start_date as line_item_start_date,
        sum(isoli.line_item_quantity) as line_item_quantity

    from
        {{ ref('int_salesforce_opportunity_line_items') }} as isoli
        left join {{ ref('int_salesforce_opportunities') }} as iso
            on isoli.opportunity_id = iso.opportunity_id
        left join {{ ref('stg_salesforce_deel__accounts') }} as a
            on iso.account_id = a.account_id

    where
        iso.is_won
        and iso.opportunity_won_date is not null
        and lower(isoli.primary_product_code) in ('eor', 'ic', 'cor')

    group by all
),

core_contracts_mapped_to_opportunities as (
    select
        ce.organization_id,
        ce.client_legal_entity_id as legal_entity_id,
        ce.hris_profile_id,
        ce.contract_id,
        ce.primary_product_code,
        ce.contract_type,
        ce.contract_attribution_date,
        co.opportunity_id as potential_opportunity_id,
        co.line_item_quantity,
        co.line_item_start_date

    from
        core_contracts_enhanced as ce
        left join core_opportunities as co
            on 
                ce.organization_id = co.organization_id
                and ce.primary_product_code = co.primary_product_code
                and ce.contract_attribution_date >= date_trunc('month', co.line_item_start_date) - interval '1 month'

    where
        -- Exclude rejected contracts
        ce.status != 'rejected'
        -- Take only contracts that ever generated revenue
        and ce.first_revenue_date is not null
),

core_contracts_window_analyses as (
    select
        *,

        -- Counting number of contracts of the same product attributed to the opportunity "so far"
        -- This is relevant to understand whether the current contract still fits within the expected quantity
        count(1) over (
            partition by potential_opportunity_id, primary_product_code
            order by contract_attribution_date asc, contract_id asc
            rows between unbounded preceding and current row
        ) as opportunity_contract_count,
        -- We take the Opportunity ID of a prior contract of the same product associated with the same worker
        lag(potential_opportunity_id) ignore nulls over (
            partition by hris_profile_id, primary_product_code
            order by contract_attribution_date asc
        ) as same_worker_attributed_opportunity_id

    from core_contracts_mapped_to_opportunities
),

core_contracts_opportunity_attribution_strength as (
    select
        *,

        case
            -- Contracts either in the month before or the same month as the line item start date
            -- are attributed to the Opp
            when contract_attribution_date between
                date_trunc('month', line_item_start_date) - interval '1 month'
                and date_trunc('month', line_item_start_date) + interval '1 month' - interval '1 day'
                    then 'high'
            -- Contracts in the 3 months after the line item start month are attributed to the Opp 
            -- only if there are still missing contracts to reach the line item quantity
            when 
                contract_attribution_date <= date_trunc('month', line_item_start_date + interval '4 months') - interval '1 day'
                and opportunity_contract_count <= line_item_quantity
                    then 'high'
            -- Revolving door contracts are attributed to the same opportunity as the previous contract on worker level
            when same_worker_attributed_opportunity_id is not null
                then 'low'
            when potential_opportunity_id is not null
                then 'low'
            else null
        end as attribution_strength

    from core_contracts_window_analyses
),

core_contracts_attributed_to_opportunities as (
    select
        *,

        attribution_strength is not null as is_attributed,
        attribution_strength = 'high' as is_strong_attribution,

        case
            when is_attributed and same_worker_attributed_opportunity_id is not null
                then same_worker_attributed_opportunity_id
            when is_attributed
                then potential_opportunity_id
            else null
        end as attributed_opportunity_id

    from core_contracts_opportunity_attribution_strength

    -- Take only 1 opp per contract (the latest one)
    qualify dense_rank() over (partition by contract_id order by line_item_start_date desc) = 1
),

core_contracts_attributed as (
    select
        ccato.organization_id,
        ccato.legal_entity_id,
        ccato.hris_profile_id,
        ccato.contract_id,
        ccato.primary_product_code,
        ccato.contract_type,
        ccato.contract_attribution_date,
        ccato.attributed_opportunity_id,
        ccato.attribution_strength,
        ccato.is_strong_attribution,
        csp.success_plan_id as attributed_success_plan_id

    from
        core_contracts_attributed_to_opportunities as ccato
        left join core_success_plans as csp
            on
                ccato.organization_id = csp.organization_id
                and ccato.primary_product_code = csp.primary_product_code
                and ccato.contract_attribution_date >= csp.attribution_window_beginning
                and ccato.contract_attribution_date <= csp.attribution_window_end

    where ccato.is_attributed

    -- In case the contract can be associated with multiple success plans, we take the latest one
    qualify row_number() over (partition by ccato.contract_id order by csp.success_plan_id desc) = 1
),

final as (
    select
        -- IDs --
        organization_id,
        legal_entity_id,
        contract_id,
        attributed_opportunity_id,
        attributed_success_plan_id,

        -- Strings --
        primary_product_code,
        contract_type,
        attribution_strength,

        -- Booleans --
        is_strong_attribution,

        -- Dates / Timestamps --
        contract_attribution_date

    from core_contracts_attributed
)

select *

from final