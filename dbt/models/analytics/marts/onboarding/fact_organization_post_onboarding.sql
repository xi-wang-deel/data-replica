-- fact_organization_post_onboarding.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    unique_key = 'unique_key',
    tags = ['hourly', 'product', 'onboarding']
) }}

{% set product_codes = ['ic', 'eor', 'gp', 'peo', 'cor', 'mob', 'benefits'] %}

with organizations as (
    select organization_id
    from {{ ref('base_organization') }}
),

products as (
    {% for product_code in product_codes %}
        select '{{ product_code }}' as product
        {% if not loop.last %}union all{% endif %}
    {% endfor %}
),

organization_product_spine as (
    select
        organizations.organization_id,
        products.product
    from organizations
        cross join products
),

contract_products as (
    select
        organization_id,
        contract_id,
        date,
        'ic' as product
    from {{ ref('int_contract_activity_daily') }}
    where contract_type_main = 'ic' and is_active_on_date
    union all
    select
        organization_id,
        contract_id,
        date,
        'eor' as product
    from {{ ref('int_contract_activity_daily') }}
    where contract_type_main = 'eor' and is_active_on_date
    union all
    select
        organization_id,
        contract_id,
        date,
        'gp' as product
    from {{ ref('int_contract_activity_daily') }}
    where contract_type_main = 'gp' and is_active_on_date
    union all
    select
        organization_id,
        contract_id,
        date,
        'peo' as product
    from {{ ref('int_contract_activity_daily') }}
    where contract_type_main = 'peo' and is_active_on_date
    union all
    select
        organization_id,
        contract_id,
        date,
        'cor' as product
    from {{ ref('int_contract_activity_daily') }}
    where is_shielded and is_active_on_date
    union all
    select
        organization_id,
        contract_id,
        date,
        'mob' as product
    from {{ ref('int_contract_activity_daily') }}
    where has_mobility_revenue and is_active_on_date
    union all
    select
        daily.organization_id,
        daily.contract_id,
        daily.date,
        'benefits' as product
    from {{ ref('int_contract_activity_daily') }} as daily
        inner join {{ ref('int_contracts') }} as contracts on daily.contract_id = contracts.contract_id
    where contracts.has_benefits = true and contracts.contract_type_main = 'eor' and daily.is_active_on_date
),

active_contracts_agg as (
    select
        cp.organization_id,
        cp.product,
        count(distinct case when cp.date = dateadd(day, 30, onb.setup_basic_completed_at::date) then cp.contract_id end)
            as active_contracts_30_days_after_onboarding,
        count(distinct case when cp.date = dateadd(day, 90, onb.setup_basic_completed_at::date) then cp.contract_id end)
            as active_contracts_90_days_after_onboarding,
        count(distinct case when cp.date = dateadd(day, 180, onb.setup_basic_completed_at::date) then cp.contract_id end)
            as active_contracts_180_days_after_onboarding
    from contract_products as cp
        inner join {{ ref('int_organization_onboarding_pivoted') }} as onb
            on cp.organization_id::varchar = onb.organization_id::varchar
    where
        onb.setup_basic_completed_at is not null
        and cp.date in (
            dateadd(day, 30, onb.setup_basic_completed_at::date),
            dateadd(day, 90, onb.setup_basic_completed_at::date),
            dateadd(day, 180, onb.setup_basic_completed_at::date)
        )
    group by all
),

revenue_sources as (
    -- By primary_product_code
    select
        organization_id,
        reporting_date,
        primary_product_code as product,
        revenue_usd
    from {{ ref('int_organization_revenue_daily') }}
    where primary_product_code in ('ic', 'eor', 'gp', 'peo', 'cor', 'mob', 'deel_hr')

    union all

    -- Benefits, identified by business_unit
    select
        organization_id,
        reporting_date,
        'benefits' as product,
        revenue_usd
    from {{ ref('int_organization_revenue_daily') }}
    where business_unit = 'benefits' and primary_product_code = 'no_primary_product_attributed'
),

revenue_agg as (
    select
        rev.organization_id,
        rev.product,
        sum(case when rev.reporting_date <= dateadd(day, 30, onb.setup_basic_completed_at::date) then rev.revenue_usd else 0 end)
            as revenue_30_days_after_onboarding,
        sum(case when rev.reporting_date <= dateadd(day, 90, onb.setup_basic_completed_at::date) then rev.revenue_usd else 0 end)
            as revenue_90_days_after_onboarding,
        sum(case when rev.reporting_date <= dateadd(day, 180, onb.setup_basic_completed_at::date) then rev.revenue_usd else 0 end)
            as revenue_180_days_after_onboarding
    from revenue_sources as rev
        inner join {{ ref('int_organization_onboarding_pivoted') }} as onb
            on rev.organization_id::varchar = onb.organization_id::varchar
    where
        onb.setup_basic_completed_at is not null
        and rev.reporting_date >= onb.setup_basic_completed_at::date
        and rev.reporting_date <= dateadd(day, 180, onb.setup_basic_completed_at::date)
    group by all
),

adoption_agg as (
    select
        usage.organization_id,
        case
            when usage.feature_name = 'ic_contracts' then 'ic'
            when usage.feature_name = 'eor_contracts' then 'eor'
            when usage.feature_name = 'eor_mobility_contracts' then 'mob'
            when usage.feature_name = 'peo_contracts' then 'peo'
            when usage.feature_name = 'gp_contracts' then 'gp'
            when usage.feature_name = 'ic_shielded_contracts' then 'cor'
            when usage.feature_name = 'deel_hr' then 'deel_hr'
            when usage.feature_name = 'eor_benefits' then 'benefits'
        end as product,
        boolor_agg(case when usage.reporting_date = dateadd(day, 30, onb.setup_basic_completed_at::date) then usage.is_adopted end)
            as is_adopted_30_days_after_onboarding,
        boolor_agg(case when usage.reporting_date = dateadd(day, 90, onb.setup_basic_completed_at::date) then usage.is_adopted end)
            as is_adopted_90_days_after_onboarding,
        boolor_agg(case when usage.reporting_date = dateadd(day, 180, onb.setup_basic_completed_at::date) then usage.is_adopted end)
            as is_adopted_180_days_after_onboarding,
        boolor_agg(case when usage.reporting_date = current_date - 1 then usage.is_adopted end) as is_adopted_now,
        boolor_agg(usage.is_adopted) as has_ever_adopted
    from {{ ref('fact_organization_product_features_usage_daily') }} as usage
        inner join {{ ref('int_organization_onboarding_pivoted') }} as onb
            on usage.organization_id::varchar = onb.organization_id::varchar
    where
        usage.metric_category = 'adoption'
    group by all
),

final_joined as (
    select
        {{ dbt_utils.generate_surrogate_key(['spine.organization_id', 'spine.product']) }} as unique_key,
        spine.organization_id,
        spine.product,
        coalesce(contracts.active_contracts_30_days_after_onboarding, 0) as active_contracts_30_days_after_onboarding,
        coalesce(contracts.active_contracts_90_days_after_onboarding, 0) as active_contracts_90_days_after_onboarding,
        coalesce(contracts.active_contracts_180_days_after_onboarding, 0) as active_contracts_180_days_after_onboarding,
        coalesce(revenue.revenue_30_days_after_onboarding, 0) as revenue_30_days_after_onboarding,
        coalesce(revenue.revenue_90_days_after_onboarding, 0) as revenue_90_days_after_onboarding,
        coalesce(revenue.revenue_180_days_after_onboarding, 0) as revenue_180_days_after_onboarding,
        coalesce(adoption.is_adopted_30_days_after_onboarding, false) as is_adopted_30_days_after_onboarding,
        coalesce(adoption.is_adopted_90_days_after_onboarding, false) as is_adopted_90_days_after_onboarding,
        coalesce(adoption.is_adopted_180_days_after_onboarding, false) as is_adopted_180_days_after_onboarding,
        coalesce(adoption.is_adopted_now, false) as is_adopted_now,
        coalesce(adoption.has_ever_adopted, false) as has_ever_adopted
    from organization_product_spine as spine
        left join active_contracts_agg as contracts
            on
                spine.organization_id = contracts.organization_id
                and spine.product = contracts.product
        left join revenue_agg as revenue
            on
                spine.organization_id = revenue.organization_id
                and spine.product = revenue.product
        left join adoption_agg as adoption
            on
                spine.organization_id = adoption.organization_id
                and spine.product = adoption.product
),

final as (
    select
        unique_key,
        organization_id,
        product,
        active_contracts_30_days_after_onboarding,
        active_contracts_90_days_after_onboarding,
        active_contracts_180_days_after_onboarding,
        revenue_30_days_after_onboarding,
        revenue_90_days_after_onboarding,
        revenue_180_days_after_onboarding,
        is_adopted_30_days_after_onboarding,
        is_adopted_90_days_after_onboarding,
        is_adopted_180_days_after_onboarding,
        is_adopted_now,
        has_ever_adopted
    from final_joined
)

select *
from final
