-- int_deel_compensation_org_users

{{
  config(
    materialized = 'table',
    schema = 'deel_hr',
    tags = ['daily']
  )
}}

with organizations_base as (
    select *
    from {{ ref('stg_compensation_management_public_stream__organizations') }}
),

users as (
    select *
    from {{ ref('stg_compensation_management_public_stream__users') }}
),

user_organizations as (
    select *
    from {{ ref('stg_compensation_management_public_stream__user_organizations') }}
),

currencies as (
    select *
    from {{ ref('stg_compensation_management_public_stream__currencies') }}
),

organizations as (
    select
        organizations_base.*,
        count(distinct currencies.id) as currency_count
    from organizations_base
    left join currencies on organizations_base.id = currencies.organization_id
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['organizations.deel_organization_id', 'user_organizations.deel_user_id']) }} as unique_key,
        organizations.deel_organization_id as organization_id,
        organizations.name as organization_name,
        organizations.default_currency_code as organization_default_currency,
        organizations.currency_count as organization_custom_currency_count,
        iff(organizations.currency_count > 0, true, false) as is_using_custom_currencies,
        user_organizations.deel_user_id as user_id,
        users.name as user_name,
        users.email as user_email,
        null as is_admin_user,

        -- timestamps
        organizations.updated_at as org_updated_at,
        organizations.created_at as org_created_at,
        users.created_at as user_created_at,
        users.disabled_at as user_disabled_at,
        users.updated_at as user_updated_at

    from organizations
        inner join user_organizations on organizations.id = user_organizations.organization_id
        inner join users on user_organizations.user_id = users.id
)

select *
from final
