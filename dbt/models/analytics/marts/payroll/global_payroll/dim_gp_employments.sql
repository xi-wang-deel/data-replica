-- dim_gp_employments.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with gp_employments as (
    select *
    from {{ ref('int_deel_employment_enriched') }}
    where contract_type_main = 'gp'
),

onboarding_completed_timestamps as (
    select -- get unique rows and types for each Profile_id. There are many IDs in the original table for the same profile and step.
        pe.profile_event_id,
        pe.profile_id,
        trim(pe.payload['current'], '"') as current_step,
        pe.created_at as onboarding_completed_at
    from {{ ref('stg_deel_public__profile_events') }} as pe
    where
        pe.type = 'onboarding.step_completed'
        and pe.created_at > '2022-07-07 06:00:00.000000000' -- datetime of implementing the onboarding steps
        and current_step = 'ONBOARDING_COMPLETED'
    qualify row_number() over (partition by pe.profile_id, current_step order by pe.profile_event_id asc) = 1
),

last_logged_in_at as (
    select
        profile_id,
        last_login as last_login_at
    from {{ ref('stg_deel_public__profile') }}
    where last_login is not null
),

gp_onboarding_emails as (
    select
        last_profile_id,
        email_address,
        row_number() over (partition by email_address order by email_delivered_at asc) as email_order,
        object_construct('email_template', email_template_name, 'email_delivered_at', email_delivered_at) as email_object
    from {{ ref('int_emails') }}
    where
        email_source = 'aws'
        and is_employee = false
        and email_template_name in (
            'GP_EMPLOYEE_ACTIVATE_ACCOUNT', 'GP_CLIENT_EMPLOYEE_ONBOARDING_DEADLINE_SECOND_REMINDER',
            'GP_EMPLOYEE_ONBOARDING_DEADLINE_FIRST_REMINDER', 'GP_EMPLOYEE_ONBOARDING_DEADLINE_SECOND_REMINDER'
        )
),

gp_emails_aggregated as (
    select
        last_profile_id,
        email_address,
        object_agg(email_order, email_object) as gp_onboarding_emails
    from gp_onboarding_emails
    group by 1, 2
),

gp_contracts as (
    select
        fc.contract_oid,
        fc.worker_profile_id as contractor_profile_id,
        fc.status,
        fc.people_list_status,
        fc.organization_id,
        fc.name,
        o.onboarding_completed_at,
        fc.created_at,
        fc.expected_end_date as completion_date,
        fc.contract_state as state,
        fc.creator_profile_id,
        p.is_deel_employee as is_creator_deel_employee,
        p.email as creator_email,
        p.name as creator_name
    from
        {{ ref('int_contracts') }} as fc
        left join onboarding_completed_timestamps as o
            on fc.worker_profile_id = o.profile_id
        left join {{ ref('dim_profile') }} as p
            on fc.creator_profile_id = p.profile_id
    where fc.contract_type = 'global_payroll'
),

--employees who move within entities in the same org
employees_entity_transfer as (
    select gp_contracts.contractor_profile_id
    from
        gp_employments
        left join gp_contracts
            on gp_employments.contract_oid = gp_contracts.contract_oid
    group by 1
    having
        count(distinct gp_contracts.organization_id) = 1
        and count(distinct gp_employments.payroll_legal_entity_id) > 1
),

gp_employee_onboarding as (
    select *
    from {{ ref('int_gp_employee_onboarding') }}
    qualify row_number() over (partition by employment_id order by user_created_at desc) = 1
),

final as (
    select
        -- IDs
        gp_employments.employment_id,
        gp_employments.contract_oid,
        gp_employments.payroll_legal_entity_id,
        gp_employments.payroll_organization_id,
        gp_employments.payroll_settings_id,
        gp_employments.contract_id as gp_contract_id,
        gp_employments.client_team_id,
        gp_contracts.organization_id,
        gp_contracts.contractor_profile_id,

        -- Strings
        gp_contracts.status as contract_status,
        gp_contracts.people_list_status,
        gp_contracts.name as name,
        gp_employments.employee_number,
        gp_employments.employment_country,
        coalesce(gp_employments.employment_state, gp_contracts.state) as employment_state,
        gpeo.onboarding_method,
        gpeo.integration_type,
        'https://admin.deel.network/contracts/' || gp_employments.contract_oid as admin_link_to_contract,
        payroll_settings.payroll_settings_name,
        gp_contracts.creator_profile_id,
        gp_contracts.is_creator_deel_employee,
        gp_contracts.creator_email,
        gp_contracts.creator_name,

        -- Numerics
        gp_employments.registration_lead_time,
        timestampdiff(hour, gp_contracts.created_at, gp_contracts.onboarding_completed_at) as hours_to_onboard,

        -- Booleans
        payroll_settings.is_payroll_entity_setting_active,
        gp_employments.is_migrated_from_previous_payroll_provider,
        gp_employments.is_registered_by_icp,
        coalesce(ll.last_login_at is not null, false) as has_employee_profile_logged_in,
        gpeo.was_created_via_integration,
        gpeo.was_created_via_mass_upload,
        coalesce(
            row_number() over (partition by gp_contracts.contractor_profile_id order by gp_contracts.created_at asc) = 1,
            false
        ) as is_profiles_first_gp_contract, -- first gp contract logic for onboarding filtering
        eet.contractor_profile_id is not null as is_employee_entity_transfer,

        -- Timestamps
        gpeo.user_created_at,
        gp_contracts.created_at as contract_created_at,
        gp_employments.starter_cycle_start_date,
        gp_employments.leaver_cycle_start_date,
        gp_employments.employment_payroll_settings_effective_date,
        gp_employments.first_cycle_start_date,
        gp_employments.last_cycle_start_date,
        gp_employments.first_regular_cycle_start_date,

        -- Employee onboarding related timestamps
        gp_employments.onboarding_due_date,
        gp_contracts.onboarding_completed_at,
        gp_contracts.completion_date,
        ll.last_login_at,
        gpeo.compliance_docs_completed_at,
        gpeo.additional_details_completed_at,
        gpeo.bank_details_completed_at,

        -- Semi-structured Data
        gpa.gp_onboarding_emails

    from
        gp_employments
        left join gp_contracts
            on gp_employments.contract_oid = gp_contracts.contract_oid
        left join last_logged_in_at as ll
            on gp_contracts.contractor_profile_id = ll.profile_id
        left join gp_emails_aggregated as gpa
            on gp_contracts.contractor_profile_id = gpa.last_profile_id
        left join gp_employee_onboarding as gpeo
            on gp_employments.employment_id = gpeo.employment_id
        left join employees_entity_transfer as eet
            on gp_contracts.contractor_profile_id = eet.contractor_profile_id
        left join {{ ref('stg_deel_employment__payroll_settings') }} as payroll_settings
            on gp_employments.payroll_settings_id = payroll_settings.payroll_settings_id
)

select *
from final
