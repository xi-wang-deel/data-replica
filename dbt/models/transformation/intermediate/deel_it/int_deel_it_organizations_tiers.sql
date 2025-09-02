-- int_deel_it_organizations_tiers

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with organizations as (

    select
        id as organization_id,
        created_at::date as organization_created_date,
        status as organization_status
    from {{ ref('stg_deel_it_public__organizations') }}
    where organization_status = 'active'

),

deel_it_activated as (
    select
        deel_hofy_orgs.organization_id as deel_organization_id,
        deel_hofy_orgs.hofy_organization_id,
        deel_org.deel_it_activated_at::date as deel_it_activated_date,
        coalesce(lower(deel_org.deel_it_status) = 'enabled', false) or deel_hofy_orgs.organization_id is not null as is_deel_it_enabled
    from {{ ref('int_deel_it_hofy_deel_org_mappings') }} as deel_hofy_orgs
        inner join {{ ref('stg_deel_public__organizations') }} as deel_org
            on deel_hofy_orgs.organization_id = deel_org.organization_id
),


-- this free/paid tier logic is only applicable for organizations on the new 'per_seat' platform tier
-- previously we had bundled orgs with tiers like org_pro_based_lite, pro etc. these are legacy and will be phased out in preference of the new 'per_seat' tier
platform_tier_configs as (

    select
        organization_id,
        platform_tier
    from {{ ref('stg_deel_it_public__platform_tier_configs') }}
    where platform_tier = 'per_seat'

),

organization_contracts as (

    select
        contract_id,
        organization_id,
        created_at::date as contract_created_date,
        start_on::date as contract_start_date,
        end_on::date as contract_end_date,
        monthly_seat_price_amount,
        paid_seats,
        contract_term,
        contract_type -- added here as it's likely we need it when calculating churn in next 1-2 months. 
    from {{ ref('stg_deel_it_public__organization_contracts') }}

),

organizations_with_contracts as (

    -- Join organizations with contracts to determine tier eligibility
    -- Left join captures organizations without contracts (Free tier)
    select
        org.organization_id,
        dit.deel_organization_id,
        org.organization_created_date,
        org.organization_status,
        oc.contract_id,
        oc.contract_created_date,
        oc.contract_start_date,
        oc.contract_end_date,
        oc.monthly_seat_price_amount,
        oc.paid_seats,
        oc.contract_term,
        oc.contract_type,
        dit.deel_it_activated_date,
        dit.is_deel_it_enabled,
        least(dit.deel_it_activated_date, '2025-07-01'::date) as start_date_for_free_tier
    from organizations as org
        left join organization_contracts as oc
            on org.organization_id = oc.organization_id
        inner join platform_tier_configs as ptc -- only include orgs with 'per_seat' tier
            on org.organization_id = ptc.organization_id
        inner join deel_it_activated as dit
            on org.organization_id = dit.hofy_organization_id


),

date_spine as (

    select date_day as daily_date
    from {{ ref('int_deel_it_calender') }}
    where
        date_day >= '2020-01-01'::date
        --Include next three years
        and date_day <= (current_date() + interval '3 years')

),

daily_spine as (

    -- Create daily records for each organization to track tier changes over time
    select
        org.organization_id,
        org.deel_organization_id,
        ds.daily_date,
        org.organization_created_date,
        org.contract_created_date,
        org.contract_start_date,
        org.contract_end_date,
        org.organization_status,
        org.contract_id,
        org.monthly_seat_price_amount,
        org.paid_seats,
        org.contract_term,
        org.deel_it_activated_date,
        org.contract_type,
        org.is_deel_it_enabled
    from organizations_with_contracts as org
        inner join date_spine as ds
            on
                ds.daily_date between org.start_date_for_free_tier
                and coalesce(org.contract_end_date, current_date())
),

tier_logic as (

    -- Determine tier status: Free until active contract, Paid during active contract period
    select
        organization_id,
        deel_organization_id,
        daily_date,
        organization_created_date,
        contract_created_date,
        contract_start_date,
        contract_end_date,
        organization_status,
        contract_id,
        monthly_seat_price_amount,
        paid_seats,
        contract_term,
        contract_type,
        deel_it_activated_date,
        is_deel_it_enabled,
        case
            when
                contract_start_date is not null
                and daily_date >= contract_start_date
                and (contract_end_date is null or daily_date <= contract_end_date) then 'Paid'
            else 'Free'
        end as organization_tier
    from daily_spine

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['organization_id','contract_id','daily_date']) }} as unique_key,
        organization_id,
        deel_organization_id,
        daily_date,
        organization_created_date,
        contract_created_date,
        contract_start_date,
        contract_end_date,
        organization_status,
        organization_tier,
        deel_it_activated_date,
        contract_type,
        is_deel_it_enabled,
        iff(organization_tier = 'Paid', monthly_seat_price_amount, 0) as monthly_seat_price_amount,
        iff(organization_tier = 'Paid', paid_seats, 0) as paid_seats,
        iff(organization_tier = 'Paid', contract_id, null) as contract_id,
        iff(organization_tier = 'Paid', contract_term, null) as contract_term,
        -- Rank contracts by start date to identify the most relevant contract for each day
        -- Only needed when there are multiple overlapping contracts for the same organization
        -- Use daily_contract_rank = 1 to get the most recent/active contract per day
        row_number() over (partition by organization_id, daily_date order by contract_start_date) as daily_contract_rank

    from tier_logic

)

select *
from final
