-- int_deel_it_policies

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
        name as organization_name,
        organization_type,
        status as organization_status,
        created_at as organization_created_at
    from {{ ref('stg_deel_it_public__organizations') }}

),

hardware_policies as (

    select
        id as hardware_policy_id,
        name as hardware_policy_name,
        organization_id as hardware_policy_organization_id,
        allowance_amount,
        allowance_currency,
        over_budget_action,
        within_budget_action,
        allowance_products_count,
        auto_approve_first_laptop,
        team_member_create_order_enabled,
        override_company_default_contract_settings
    from {{ ref('stg_deel_it_public__hardware_policies') }}

),

it_policies as (

    select
        id as it_policy_id,
        name as policy_name,
        note as policy_note,
        color as policy_color,
        is_default as is_default_policy,
        organization_id as policy_organization_id,
        hardware_policy_id,
        snowflake_record_merged_at as policy_updated_at
    from {{ ref('stg_deel_it_public__it_policies') }}

),

product_hardware_policies as (

    select
        id as product_hardware_policy_id,
        hardware_policy_id,
        product_id
    from {{ ref('stg_deel_it_public__product_hardware_policies') }}

),

users as (

    select
        id as user_id,
        it_policy_id
    from {{ ref('stg_deel_it_public__users') }}

),

deel_organizations as (
    select
        hofy_organization_id as organization_id,
        organization_id as deel_organization_id
    from {{ ref('int_deel_it_hofy_deel_org_mappings') }}
),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['it_policies.it_policy_id',  'hardware_policies.hardware_policy_id' , 
                                             'users.user_id','organizations.organization_id', 'product_hardware_policies.product_id']) }}
            as unique_key,
        -- IDs
        users.user_id,
        organizations.organization_id,
        it_policies.it_policy_id,
        hardware_policies.hardware_policy_id,
        product_hardware_policies.product_id,
        deel_organizations.deel_organization_id,

        -- Strings
        it_policies.policy_name,
        it_policies.policy_note,
        it_policies.policy_color,
        hardware_policies.hardware_policy_name,
        organizations.organization_name,
        organizations.organization_type,
        organizations.organization_status,
        hardware_policies.over_budget_action,
        hardware_policies.within_budget_action,

        -- Numerics
        hardware_policies.allowance_amount,
        hardware_policies.allowance_products_count,


        -- Booleans
        it_policies.is_default_policy,
        hardware_policies.auto_approve_first_laptop,
        hardware_policies.team_member_create_order_enabled,
        hardware_policies.override_company_default_contract_settings,

        --Timestamps
        it_policies.policy_updated_at

    from organizations
        left join hardware_policies
            on organizations.organization_id = hardware_policies.hardware_policy_organization_id
        left join product_hardware_policies
            on hardware_policies.hardware_policy_id = product_hardware_policies.hardware_policy_id
        left join it_policies
            on hardware_policies.hardware_policy_id = it_policies.hardware_policy_id
        left join users
            on it_policies.it_policy_id = users.it_policy_id
        left join deel_organizations
            on organizations.organization_id = deel_organizations.organization_id

)

select *
from final
