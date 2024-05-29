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
        {{ ref('int_all_contracts_activity') }}
    where
        contract_type_group in ('gp', 'ic', 'eor', 'peo')
        and is_active = true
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
    select
        organization_id,
        'deel_engage' as contract_type_group,
        min(created_at::date) as first_activation
    from
        {{ ref('stg_deel_public__organization_events') }}
    where
        event_type = 'PRODUCT_ACTIVATION'
        and payload['activated']::boolean = true
        and payload['product'] = 'DEEL_ENGAGE'
    group by 1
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
)

select
    {{ dbt_utils.generate_surrogate_key(['organization.organization_id', 'product_union.contract_type_group']) }} as unique_key,
    organization.organization_id,
    product_union.contract_type_group as product,
    organization.created_date,
    product_union.first_activation as product_adoption_date,
    datediff(days, organization.created_date, product_union.first_activation) as days_to_activate
from {{ ref('dim_organization') }} as organization
    inner join product_union
        on organization.organization_id = product_union.organization_id
