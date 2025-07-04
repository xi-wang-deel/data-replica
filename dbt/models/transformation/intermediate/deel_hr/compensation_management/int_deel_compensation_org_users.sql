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

organization_admin_users as (
    select
        organizations_base.deel_organization_id,
        user_organizations.user_id
    from organizations_base
        inner join user_organizations on organizations_base.id = user_organizations.organization_id
        inner join users on user_organizations.user_id = users.id
        inner join {{ ref('int_organization_profiles') }} as p on
            p.organization_id = organizations_base.deel_organization_id
            and p.email = users.email
    where upper(p.role) in ('ORGANIZATION_ADMIN', 'COMPENSATION_MANAGEMENT_ADMIN')
),

final as (
    select distinct
        {{ dbt_utils.generate_surrogate_key(['organizations.deel_organization_id', 'user_organizations.deel_user_id']) }} as unique_key,
        organizations.deel_organization_id as organization_id,
        organizations.name as organization_name,
        organizations.default_currency_code as organization_default_currency,
        organizations.currency_count as organization_custom_currency_count,
        iff(organizations.currency_count > 0, true, false) as is_using_custom_currencies,
        user_organizations.deel_user_id as user_id,
        users.name as user_name,
        users.email as user_email,
        iff(organization_admin_users.user_id is not null, true, false) as is_admin_user,

        -- timestamps
        organizations.updated_at as org_updated_at,
        organizations.created_at as org_created_at,
        users.created_at as user_created_at,
        users.disabled_at as user_disabled_at,
        users.updated_at as user_updated_at

    from organizations
        inner join user_organizations on organizations.id = user_organizations.organization_id
        inner join users on user_organizations.user_id = users.id
        left join organization_admin_users on users.id = organization_admin_users.user_id
)

select *
from final
