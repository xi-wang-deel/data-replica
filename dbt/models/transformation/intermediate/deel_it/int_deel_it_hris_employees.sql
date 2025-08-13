-- int_deel_it_hris_employees

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with hris_employees as (

    select
        id,
        created_at,
        updated_at,
        country,
        hris_platform,
        organization_id,
        user_id,
        team,
        is_active,
        start_on,
        imported_at,
        termination_on
    from {{ ref('stg_deel_it_public__hris_employees') }}

),

hris_country_map as (

    select
        country_string,
        country_code
    from (
        values
        ('Croatia (Hrvatska)', 'HR'),
        ('France, Metropolitan', 'FR'),
        ('ARG-ARGENTINA', 'AR'),
        ('Macedonia, the former Yugoslav Republic of', 'MK'),
        ('MEX-MEXICO', 'MX'),
        ('Kosovo, Republic of', 'XK')
    ) as t (country_string, country_code)

),

org_onboarded as (

    select
        organization_id,
        min(created_at) as org_onboarded_date
    from hris_employees
    group by organization_id

),

countries as (

    select
        country_code,
        country_name,
        country_region,
        is_hofy_core_country
    from {{ ref('stg_seeds__core_countries_deel_it') }}

),

organizations as (

    select
        organizations.id,
        organizations.name as organization_name,
        countries.country_code as organization_country_code,
        countries.country_name as organization_country_name,
        countries.country_region as organization_country_region,
        countries.is_hofy_core_country as organization_country_is_core
    from {{ ref('stg_deel_it_public__organizations') }} as organizations
        inner join {{ ref('stg_deel_it_public__billing_entities') }} as billing_entities
            on organizations.id = billing_entities.organization_id
        inner join {{ ref('stg_deel_it_public__addresses') }} as addresses
            on billing_entities.billing_address_id = addresses.id
        inner join countries
            on addresses.country = countries.country_code
    where billing_entities.is_default = true

),

hofy_users as (

    select
        id as user_id,
        created_date
    from {{ ref('stg_deel_it_public__users') }}

),

final as (

    select
        hris_employees.id,
        hris_employees.created_at,
        hris_employees.updated_at,
        hris_employees.hris_platform,
        hris_employees.organization_id,
        organizations.organization_name,
        hris_employees.user_id as hofy_user_id,
        hris_employees.user_id is not null as was_ever_hofy_user,
        hris_employees.team,
        hris_employees.is_active,
        countries.country_code as employee_country_code,
        countries.country_name as employee_country_name,
        countries.country_region as employee_country_region,
        countries.is_hofy_core_country as employee_country_is_core,
        organizations.organization_country_code,
        organizations.organization_country_name,
        organizations.organization_country_region,
        organizations.organization_country_is_core,
        coalesce(
            hris_employees.start_on,
            case
                when hris_employees.created_at > org_onboarded.org_onboarded_date
                    then hris_employees.created_at
            end
        ) as employee_start_date,
        coalesce(
            hris_employees.start_on,
            hris_employees.created_at
        ) as employee_latest_start_date,
        hofy_users.created_date as employee_onboarded_to_hofy_at,
        hris_employees.termination_on as employee_end_date
    from hris_employees
        left join org_onboarded
            on hris_employees.organization_id = org_onboarded.organization_id
        left join hris_country_map
            on hris_employees.country = hris_country_map.country_string
        left join organizations
            on hris_employees.organization_id = organizations.id
        left join countries
            on countries.country_code = coalesce(hris_country_map.country_code, hris_employees.country)
        left join hofy_users
            on hris_employees.user_id = hofy_users.user_id

)

select * from final
