-- int_deel_it_users

{{
  config(
    materialized = 'table',
    schema = 'deel_it',
    tags = ['bi_daily']
  )
}}

with raw_users as (

    select
        id as user_id,
        user_name,
        email_target,
        employee_start_date,
        address_id,
        created_at,
        created_date,
        is_offboarded,
        offboarded_at,
        deel_profile_uuid,
        deel_hris_profile_uuid,
        organization_id,
        identity_id,
        zendesk_id,
        it_policy_id,
        roles,
        first_login_at,
        last_login_at,
        has_logged_on,
        has_logged_on_more_then_once
    from {{ ref('stg_deel_it_public__users') }}

),

managers as (

   
    select
        user_id,
        true as is_manager
    from  raw_users,
    lateral flatten(input => split(
    /* Remove curly braces before splitting to avoid unwanted characters in role names */
        replace(
            replace(raw_users.roles, '{', ''),
            '}', ''
        ), 
        ','
    )) as roles
    where trim(roles.value) = 'manager'

),

organizations as (

    select
        id,
        name as organization_name
    from {{ ref('stg_deel_it_public__organizations') }}

),

addresses as (

    select
        id,
        state,
        country
    from {{ ref('stg_deel_it_public__addresses') }}

),

countries as (

    select
        country_code,
        country_name,
        country_region as region,
        is_hofy_core_country as is_core
    from {{ ref('stg_seeds__core_countries_deel_it') }}

),

user_to_location as (

    select
        raw_users.user_id,
        addresses.state,
        countries.country_code,
        countries.country_name,
        countries.region,
        countries.is_core
    from raw_users
        left join addresses
            on raw_users.address_id = addresses.id
        left join countries
            on addresses.country = countries.country_code

),

contract_budget as (

    select
        id as contract_id,
        main_item_id,
        budget_used,
        budget_from_currency
    from {{ ref('int_deel_it_contracts') }}

),

items as (

    select
        id as item_id,
        location,
        assigned_user_id
    from {{ ref('stg_deel_it_public__items') }}

),

contract_budget_to_user as (

    select
        contract_budget.contract_id,
        contract_budget.budget_used,
        contract_budget.budget_from_currency,
        items.assigned_user_id,
        items.location
    from contract_budget
        left join items
            on contract_budget.main_item_id = items.item_id
    where items.location = 'with_user'

),

budget_used_per_user as (

    select
        assigned_user_id,
        coalesce(sum(budget_used), 0) as budget_used
    from contract_budget_to_user
    group by assigned_user_id

),

latest_zendesk_users as (

    select
        user_id,
        zendesk_id,
        row_number() over (
            partition by zendesk_id
            order by created_at desc
        ) as idx_zendesk_user_seq
    from raw_users

),

zendesk_users as (

    select
        user_id,
        zendesk_id
    from latest_zendesk_users
    where idx_zendesk_user_seq = 1

),

contract_to_users as (

    select
        user_id,
        min(first_contract_date) as user_first_contract_date
    from {{ ref('int_deel_it_contracts_to_users') }}
    group by user_id

),

laptop_contract_to_users as (

    select
        user_id,
        first_laptop_booked as user_first_laptop_contract_date,
        last_laptop_contract_ended as user_last_laptop_contract_end_date
    from {{ ref('int_deel_it_user_laptop_contract_status') }}

),

dse_assessment_results as (

    select
        user_id,
        count(distinct user_id) as dse_completed,
        min(submitted_date) as first_dse_submission_date,
        max(submitted_date) as latest_dse_submission_date
    from {{ ref('stg_deel_it_public__dse_assessment_results') }}
    group by user_id

),

hardware_policies as (

    select
        id,
        name,
        allowance_amount,
        allowance_currency
    from {{ ref('stg_deel_it_public__hardware_policies') }}

),

it_policies as (

    select
        id,
        is_default,
        organization_id,
        hardware_policy_id
    from {{ ref('stg_deel_it_public__it_policies') }}

),

user_emails as (

    select
        identity_id,
        work_email,
        personal_email,
        work_email_domain
    from {{ ref('int_deel_it_user_emails') }}

),

final as (

    select
        raw_users.user_id,
        raw_users.deel_profile_uuid,
        raw_users.deel_hris_profile_uuid,
        raw_users.user_name,
        user_emails.work_email,
        user_emails.personal_email,
        user_emails.work_email_domain,
        raw_users.email_target,
        raw_users.created_date,
        raw_users.employee_start_date,
        user_to_location.state,
        user_to_location.country_code,
        user_to_location.country_name,
        user_to_location.region,
        user_to_location.is_core,
        raw_users.is_offboarded,
        raw_users.offboarded_at,
        cast(raw_users.offboarded_at as date) as offboarded_date,
        raw_users.organization_id,
        organizations.organization_name,
        zendesk_users.zendesk_id,
        hardware_policies.name as hardware_policy_name,
        hardware_policies.allowance_amount as hardware_allowance_amount,
        hardware_policies.allowance_currency as hardware_allowance_currency,
        budget_used_per_user.budget_used,
        coalesce(managers.is_manager, false) as is_manager,
        contract_to_users.user_first_contract_date,
        not coalesce(contract_to_users.user_first_contract_date is null, false) as has_been_equipped,
        raw_users.first_login_at,
        raw_users.last_login_at,
        raw_users.has_logged_on,
        raw_users.has_logged_on_more_then_once,
        laptop_contract_to_users.user_first_laptop_contract_date,
        laptop_contract_to_users.user_last_laptop_contract_end_date,
        not coalesce(laptop_contract_to_users.user_first_laptop_contract_date is null, false) as has_been_equipped_with_laptop,
        coalesce(dse_assessment_results.dse_completed = 1, false) as dse_completed,
        dse_assessment_results.first_dse_submission_date,
        dse_assessment_results.latest_dse_submission_date,
        case
            when it_policies.is_default = true
                then 'Free'
            when it_policies.is_default = false
                then 'Paid'
        end as seat_policy_type
    from raw_users
        left join user_to_location
            on raw_users.user_id = user_to_location.user_id
        left join budget_used_per_user
            on raw_users.user_id = budget_used_per_user.assigned_user_id
        left join organizations
            on raw_users.organization_id = organizations.id
        left join zendesk_users
            on raw_users.user_id = zendesk_users.user_id
        left join managers
            on raw_users.user_id = managers.user_id
        left join contract_to_users
            on raw_users.user_id = contract_to_users.user_id
        left join laptop_contract_to_users
            on raw_users.user_id = laptop_contract_to_users.user_id
        left join dse_assessment_results
            on raw_users.user_id = dse_assessment_results.user_id
        left join it_policies
            on raw_users.it_policy_id = it_policies.id
        left join hardware_policies
            on it_policies.hardware_policy_id = hardware_policies.id
        left join user_emails
            on raw_users.identity_id = user_emails.identity_id

)

select *
from final
