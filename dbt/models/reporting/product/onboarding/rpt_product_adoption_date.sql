-- rpt_product_adoption_date

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'onboarding',
    tags = ['daily']
) }}


with core_product as (
    select
        organization_id,
        contract_type_group,
        min(activated_at::date) as first_activation
    from
        {{ ref('int_contract_activity_daily') }}
    where
        contract_type_main in ('gp', 'ic', 'eor', 'peo')
        and
        activated_at is not null
    group by
        1, 2
),

mobility_created as (
    select
        contracts.organization_id,
        'mobility' as contract_type_group,
        min(eor_r.invoice_issued_at::date) as first_activation
    from
        {{ ref('fact_eor_revenues') }} as eor_r
        left join {{ ref('dim_contracts') }} as contracts
            on eor_r.contract_id = contracts.contract_id
    where
        eor_r.mobility_revenue_usd > 0
    group by
        1
),

deel_hr as (
    select
        organization_id,
        'deel_hr' as contract_type_group,
        min(setup_date::date) as first_activation
    from
        {{ ref('deel_hr_activation') }}
    where
        setup_date is not null
    group by
        1
),

premium_activation as (
    select
        contracts.organization_id,
        'premium' as contract_type_group,
        min(premium.created_at::date) as first_activation
    from
        {{ ref('stg_deel_public__guarantees') }} as premium
        left join {{ ref('dim_contracts') }} as contracts
            on premium.contract_id = contracts.contract_id
    group by
        1
),

deel_engage as (
-- deel engage product is only activated when the three engage subproducts are activated, therefore we need the having clause
    select
        organization_id,
        'engage' as contract_type_group,
        min(created_at::date) as first_activation
    from {{ ref('stg_deel_public__organization_events') }}
    where
        lower(event_type) = 'product_activation'
        and payload['activated']::boolean = true
        and lower(payload['product']::string) in ('deel_engage_performance', 'deel_engage_learning', 'deel_engage_career')
    group by
        1, 2
    having
        count(distinct lower(payload['product']::string)) = 3
),

deel_entities as (
    select
        organization_id,
        'deel_entities' as contract_type_group,
        created_at::date as first_activation
    from
        {{ ref('stg_deel_public__legal_entities') }}
    qualify
        row_number() over (partition by organization_id order by created_at desc) = 2
),

background_checks as (
    select
        organization_id,
        'background_checks' as contract_type_group,
        min(created_at) as first_activation
    from
        {{ ref('fact_background_checks') }}
    group by
        1, 2
),

deel_integrations as (
    select
        organization_id as organization_id,
        integration_category,
        min(integration_activated_at) as first_activation
    from {{ ref('fact_integrations') }}
    where
        integration_activated_at <= current_date()
        and
        integration_category in ('accounting', 'calendar', 'hris', 'company communications')
    group by
        1, 2
),

shield as (
    select
        contracts.organization_id,
        'shield' as contract_type_group,
        min(shield.created_at) as first_activation
    from
        {{ ref('stg_deel_public__shield_contracts') }} as shield
        left join {{ ref('dim_contracts') }} as contracts
            on shield.contract_id = contracts.contract_id
    group by
        1, 2
),

equity as (
    select
        organization_id,
        'equity' as contract_type_group,
        min(created_at) as first_activation
    from
        {{ ref('stg_deel_public__equity_enabled_organizations') }}
    where
        is_enabled = true
    group by
        1, 2
),

equipment as (
    select
        any_equipment_organization_id,
        'equipment' as contract_type_group,
        min(activated_at) as first_activation
    from
        {{ ref('int_equipment_activity') }}
    group by
        1, 2
),

wework as (
    select
        organization_id,
        'wework' as contract_type_group,
        min(activated_at) as first_activation
    from
        {{ ref('coworking_activity') }}
    group by
        1, 2
),

product_union as (
    select *
    from
        core_product

    union all

    select *
    from
        mobility_created

    union all

    select *
    from
        deel_hr

    union all

    select *
    from
        premium_activation

    union all

    select *
    from
        deel_engage

    union all

    select *
    from
        deel_entities

    union all

    select *
    from
        background_checks

    union all

    select *
    from
        shield

    union all

    select *
    from
        deel_integrations

    union all

    select *
    from
        equity

    union all

    select *
    from
        equipment

    union all

    select *
    from
        wework
),

first_adoption as (
    select
        organization_id,
        first_activation as org_first_activation_date,
        contract_type_group as org_first_product
    from
        product_union
    qualify
        row_number() over (partition by organization_id order by first_activation asc) = 1
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['organization.organization_id', 'product_union.contract_type_group']) }} as unique_key,
        organization.organization_id,
        product_union.contract_type_group as product,
        organization.created_date,
        product_union.first_activation as product_adoption_date,
        datediff(days, organization.created_date, product_union.first_activation) as days_to_activate,
        row_number() over (partition by organization.organization_id order by product_union.first_activation asc) as product_adoption_order,
        first_adoption.org_first_activation_date,
        first_adoption.org_first_product
    from {{ ref('dim_organization') }} as organization
        inner join product_union
            on organization.organization_id = product_union.organization_id
        inner join first_adoption
            on organization.organization_id = first_adoption.organization_id
)

select *
from final
