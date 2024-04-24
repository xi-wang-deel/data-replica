-- braze_users

{{ config(
    materialized = 'incremental',
    unique_key = 'user_profile_organization_key',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'braze_cloud_ingestion',
    tags = ['daily'],
    on_schema_change = 'append_new_columns'
) }}

-- All user and organization level properties we want to export to Braze
{% set properties = [
    'profile_type', 'is_eligible_for_advance', 'role', 'first_name', 'last_name', 'salesforce_account_name',
    'company_size',  'company_segment', 'account_csm_segment', 'owned_entities', 'onboarding_journey_types', 'csm_name',
    'csm_email_alias', 'csm_calendar_link', 'max_num_eors_by_country', 'num_eors_last_30_days', 'has_had_timeoff_request',
    'has_used_workflows', 'deel_hr_enabled', 'has_active_eor', 'has_active_ic', 'first_contract_start_date',
    'first_shield_contractor_start_date', 'num_active_contracts', 'is_main_poc', 'has_paid_invoice', 'is_scale_control_group',
    'has_multiple_entities', 'account_company_hq_country_name', 'survey_submission_list', 'product_of_interest_list',
    'has_embedded_payroll_enabled', 'has_active_gp', 'has_active_shield', 'has_active_peo', 'current_accounting_software',
    'current_hris', 'current_contractor_eor_provider', 'current_domestic_payroll_provider', 'is_in_onboarding',
    'eor_hiring_objectives_list', 'is_churned', 'profile_country'] %}

{% set old_column_names = get_column_names_in_table(this) %}

with organizations as (
    select * from {{ ref('dim_organization') }}
),

base_contracts as (
    select * from {{ ref('int_contracts') }}
),

workflows as (
    select distinct organization_id
    from {{ ref('deel_hr_workflows') }}
),

time_off_requests as (
    select distinct organization_id
    from {{ ref('time_off_requests') }}
),

salesforce_accounts as (
    select *
    from {{ ref('stg_salesforce_deel__accounts') }}
),

salesforce_opportunities as (
    select *
    from {{ ref('stg_salesforce_deel__opportunities') }}
    where stage_name = 'Onboarding'
),

salesforce_onboarding_orgs as (
    select
        distinct organization_id
    from
        salesforce_opportunities so
        join salesforce_accounts sa
            on so.account_id = sa.account_id
),

salesforce_users as (
    select *
    from {{ ref('salesforce_users_daily') }}
    where partition_date = max_partition_date
),

gainsight_users as (
    select *
    from {{ ref('stg_gainsight_deel__user') }}
),

gainsight_company as (
    select *
    from {{ ref('stg_gainsight_deel__company') }}
),

invoices as (
    select distinct organization_id
    from {{ ref('fact_invoices') }}
    where is_paid
),

embedded_payroll as (
    select distinct organization_id
    from {{ ref('dim_gp_entities') }}
    where has_embedded_payroll_enabled
),

products_of_interest as (
    select * from {{ ref('dim_products_of_interests') }}
),

application_survey_submissions as (
    select * from {{ ref('application_survey_submissions') }}
),

eor_contracts as (
    select * from {{ ref('dim_eor_contracts') }}
),

contractor_contracts as (
    select
        worker_profile_id as contractor_profile_id,
        count(*) as num_active_contracts
    from
        base_contracts
    where
        is_active_now
    group by 1
    having num_active_contracts > 0
),

organization_contracts as (
    select
        organization_id,
        min(case
            when
                is_active_now
                then effective_date::date
        end) as first_contract_start_date,
        min(case
            when
                is_shielded
                and contract_type in ('payg_tasks', 'pay_as_you_go_time_based', 'ongoing_time_based', 'payg_milestones')
                then created_at
        end) as first_shield_contractor_start_date,
        max(contract_type = 'eor') as has_active_eor,
        max(contract_type in ('payg_tasks', 'pay_as_you_go_time_based', 'ongoing_time_based', 'payg_milestones')
        ) as has_active_ic,
        max(contract_type = 'global_payroll') as has_active_gp,
        max(
            is_shielded and contract_type in (
                'payg_tasks', 'pay_as_you_go_time_based', 'ongoing_time_based', 'payg_milestones'
            )
        ) as has_active_shield,
        max(contract_type = 'peo') as has_active_peo,
        count(case
            when
                contract_type = 'eor'
                and created_at > current_date - 30 then 1
        end) as num_eors_last_30_days,
        count(*) as num_active_contracts
    from base_contracts
    where
        is_active_now
    group by 1
    having num_active_contracts > 0
),

eors_by_country as (
    select
        organization_id,
        country,
        count(*) as max_num_eors_by_country
    from base_contracts
    where contract_type = 'eor'
    group by 1, 2
    qualify row_number() over (partition by organization_id order by max_num_eors_by_country desc) = 1
),

salesforce as (
    select
        salesforce_accounts.organization_id,
        salesforce_accounts.csm_id,
        salesforce_accounts.account_name as salesforce_account_name,
        salesforce_accounts.account_csm_segment,
        salesforce_accounts.owned_entities,
        salesforce_accounts.account_company_hq_country_name,
        salesforce_accounts.current_accounting_software,
        salesforce_accounts.current_hris,
        salesforce_accounts.current_contractor_eor_provider,
        salesforce_accounts.current_domestic_payroll_provider,
        min(salesforce_opportunities.onboarding_journey_types) as onboarding_journey_types
    from
        salesforce_accounts
        left join salesforce_opportunities
            on
                salesforce_accounts.account_id = salesforce_opportunities.account_id
                and salesforce_opportunities.onboarding_journey_types in (
                    'IC - Drip Campaign', 'Deel HR - Drip Campaign;IC - Drip Campaign'
                )
    {{ dbt_utils.group_by(n=10) }}
),

csm as (
    select
        salesforce_users.user_id,
        salesforce_users.name,
        split_part(salesforce_users.email, '@', 1) as email_alias,
        gainsight_users.calendar_link
    from
        salesforce_users
        left join gainsight_users
            on salesforce_users.user_id = gainsight_users.sf_user_id

),

gainsight_stages as (
    select
        organization_id,
        gs_onboarding_stage = 'Onboarding' as is_in_onboarding
    from gainsight_company
),

survey_submissions_by_organization as (
    select
        organization_id,
        listagg(distinct application_name, ', ') within group (order by application_name) as survey_submission_list
    from application_survey_submissions
    group by 1
),

products_of_interest_by_organization as (
    select
        organization_id,
        listagg(distinct product_name, ', ') within group (order by product_name) as product_of_interest_list
    from products_of_interest
    group by 1
),

eor_hiring_objectives as (
    select
        organization_id,
        listagg(distinct hiring_objective, ', ') within group (order by hiring_objective) as eor_hiring_objectives_list
    from eor_contracts
    group by 1
),

organization_properties as (
    select
        -- IDs
        organizations.organization_id,
        organizations.poc_profile_id,
        organizations.poc_email,
        organizations.count_entities > 1 as has_multiple_entities,
        salesforce.salesforce_account_name,
        salesforce.account_company_hq_country_name,
        split_part(organizations.company_size_segment, ': ', 2) as company_size,
        split_part(organizations.company_size_segment, ': ', 1) as company_segment,
        salesforce.owned_entities,
        salesforce.account_csm_segment,
        salesforce.onboarding_journey_types,
        salesforce.current_accounting_software,
        salesforce.current_hris,
        salesforce.current_contractor_eor_provider,
        salesforce.current_domestic_payroll_provider,
        csm.name as csm_name,
        csm.email_alias as csm_email_alias,
        csm.calendar_link as csm_calendar_link,
        survey_submissions_by_organization.survey_submission_list,
        products_of_interest_by_organization.product_of_interest_list,
        eor_hiring_objectives.eor_hiring_objectives_list,
        organization_contracts.num_eors_last_30_days,
        eors_by_country.max_num_eors_by_country,
        time_off_requests.organization_id is not null as has_had_timeoff_request,
        workflows.organization_id is not null as has_used_workflows,
        invoices.organization_id is not null as has_paid_invoice,
        embedded_payroll.organization_id is not null as has_embedded_payroll_enabled,
        right(organizations.organization_id::varchar, 1) = '0' as is_scale_control_group,
        organizations.deel_hr_enabled,
        organization_contracts.has_active_eor,
        organization_contracts.has_active_ic,
        organization_contracts.has_active_gp,
        organization_contracts.has_active_shield,
        organization_contracts.has_active_peo,
        organizations.is_churn as is_churned,
        gainsight_stages.is_in_onboarding,
        organization_contracts.first_contract_start_date,
        organization_contracts.first_shield_contractor_start_date

    from organizations
        left join organization_contracts
            on organizations.organization_id = organization_contracts.organization_id
        left join eors_by_country
            on organizations.organization_id = eors_by_country.organization_id
        left join time_off_requests
            on organizations.organization_id = time_off_requests.organization_id
        left join workflows
            on organizations.organization_id = workflows.organization_id
        left join salesforce
            on organizations.organization_id = salesforce.organization_id
        left join csm
            on salesforce.csm_id = csm.user_id
        left join invoices
            on organizations.organization_id = invoices.organization_id
        left join embedded_payroll
            on organizations.organization_id = embedded_payroll.organization_id
        left join survey_submissions_by_organization
            on organizations.organization_id = survey_submissions_by_organization.organization_id
        left join products_of_interest_by_organization
            on organizations.organization_id = products_of_interest_by_organization.organization_id
        left join gainsight_stages
            on organizations.organization_id = gainsight_stages.organization_id
        left join eor_hiring_objectives
            on organizations.organization_id = eor_hiring_objectives.organization_id
        left join salesforce_onboarding_orgs
            on organizations.organization_id = salesforce_onboarding_orgs.organization_id
     where
        organization_contracts.organization_id is not null
        or salesforce_onboarding_orgs.organization_id is not null
),

roles as (
    select
        profile_id,
        organization_id,
        role
    from {{ ref('stg_deel_public__organization_profiles') }}
),

profiles as (
    select
        user_id,
        email,
        first_name,
        last_name,
        profile_id,
        profile_type,
        country as profile_country,
        is_eligible_for_advance
    from {{ ref('dim_profile') }}
    where not is_unsubscribed
),

-- One row per user+profile+organization. Note that users can have multiple profiles in an org, and the same profile ID
-- can belong to multiple orgs, but the combination of all three IDs will always be unique. We use COALESCE to set
-- default values to be able to distinguish between:
-- Properties that are null because they have not changed since the last sync (we don't want to export those)
-- Properties that have changed from having a value to being null (we do want to export those)

users_all_orgs as (
    select
        profiles.user_id,
        profiles.profile_id,
        roles.organization_id,
        profiles.email,
        coalesce(profiles.first_name, '') as first_name,
        coalesce(profiles.last_name, '') as last_name,
        coalesce(roles.role, '') as role,
        coalesce(profiles.profile_type, '') as profile_type,
        coalesce(profiles.profile_country, '') as profile_country,
        coalesce(organization_properties.has_multiple_entities, false) as has_multiple_entities,
        coalesce(profiles.is_eligible_for_advance, false) as is_eligible_for_advance,
        coalesce(organization_properties.salesforce_account_name, '') as salesforce_account_name,
        coalesce(organization_properties.account_company_hq_country_name, '') as account_company_hq_country_name,
        coalesce(organization_properties.company_size, '') as company_size,
        coalesce(organization_properties.company_segment, '') as company_segment,
        coalesce(organization_properties.owned_entities, '') as owned_entities,
        coalesce(organization_properties.account_csm_segment, '') as account_csm_segment,
        coalesce(organization_properties.onboarding_journey_types, '') as onboarding_journey_types,
        coalesce(organization_properties.current_accounting_software, '') as current_accounting_software,
        coalesce(organization_properties.current_hris, '') as current_hris,
        coalesce(organization_properties.current_contractor_eor_provider, '') as current_contractor_eor_provider,
        coalesce(organization_properties.current_domestic_payroll_provider, '') as current_domestic_payroll_provider,
        coalesce(organization_properties.csm_name, '') as csm_name,
        coalesce(organization_properties.csm_email_alias, '') as csm_email_alias,
        coalesce(organization_properties.csm_calendar_link, '') as csm_calendar_link,
        coalesce(organization_properties.survey_submission_list, '') as survey_submission_list,
        coalesce(organization_properties.product_of_interest_list, '') as product_of_interest_list,
        coalesce(organization_properties.eor_hiring_objectives_list, '') as eor_hiring_objectives_list,
        coalesce(organization_properties.num_eors_last_30_days, 0) as num_eors_last_30_days,
        coalesce(organization_properties.max_num_eors_by_country, 0) as max_num_eors_by_country,
        coalesce(contractor_contracts.num_active_contracts, 0) as num_active_contracts,
        coalesce(organization_properties.has_had_timeoff_request, false) as has_had_timeoff_request,
        coalesce(organization_properties.has_used_workflows, false) as has_used_workflows,
        coalesce(organization_properties.deel_hr_enabled, false) as deel_hr_enabled,
        coalesce(organization_properties.has_active_eor, false) as has_active_eor,
        coalesce(organization_properties.has_active_ic, false) as has_active_ic,
        coalesce(organization_properties.has_active_ic, false) as has_active_gp,
        coalesce(organization_properties.has_active_ic, false) as has_active_shield,
        coalesce(organization_properties.has_active_ic, false) as has_active_peo,
        coalesce(organization_properties.is_in_onboarding, false) as is_in_onboarding,
        coalesce(organization_properties.is_churned, false) as is_churned,
        coalesce(organization_properties.has_paid_invoice, false) as has_paid_invoice,
        coalesce(organization_properties.has_embedded_payroll_enabled, false) as has_embedded_payroll_enabled,
        coalesce(organization_properties.is_scale_control_group, false) as is_scale_control_group,
        organization_properties.first_contract_start_date as first_contract_start_date,
        organization_properties.first_shield_contractor_start_date as first_shield_contractor_start_date,
        coalesce(profiles.profile_id = organization_properties.poc_profile_id, false) as is_main_poc,
        (organization_properties.poc_profile_id is null and roles.profile_id is not null)
        or is_main_poc as is_poc
    from
        profiles
        left join roles
            on profiles.profile_id = roles.profile_id
        left join organization_properties
            on
                roles.organization_id = organization_properties.organization_id
                and roles.role = 'ORGANIZATION_ADMIN'
        left join contractor_contracts
            on profiles.profile_id = contractor_contracts.contractor_profile_id
    where
        organization_properties.organization_id is not null
        or contractor_contracts.contractor_profile_id is not null
),

-- Add a unique key based on the grain of the table, and a massive hash of all properties' values for the new entry
with_keys as (
    select
        {{ dbt_utils.generate_surrogate_key([
            'user_id',
            'profile_id',
            'organization_id'
        ]) }} as user_profile_organization_key,
        {{ dbt_utils.generate_surrogate_key(properties) }} as properties_key,
        *
    from users_all_orgs
),

{% if is_incremental() %}
-- Collect users that have already exist on Braze, possibly with other organizations
    existing_users as (
        select distinct user_id
        from {{ this }}
    ),
{% endif %}

-- Compare all newly extracted values (in with_keys) to the last version of the table (old). For all properties X that
-- have changed (including newly tracked ones that didn't exist in old), we set a boolean value X_changed, to be used
-- for building the JSON in the next step (in braze_users). We update the 'updated_at' field only for users whose
-- properties have changed since the last sync

-- change_type is set to 'New User' when the user did not exist in old; 'New Organization' if the user existed but not
-- the organization being sent, and 'New Property Values' if at least one property has changed
final as (
    {% if is_incremental() %}
        select
            with_keys.*,
            case
                when existing_users.user_id is null then 'New User'
                when old.properties_key is null then 'New Organization'
                when with_keys.properties_key != old.properties_key then 'New Property Values'
            end as change_type,
            {% for property in properties %}
                {% if property in old_column_names %}
                    with_keys.{{ property }} != old.{{ property }}
                    or (old.{{ property }} is null and with_keys.{{ property }} is not null)
                {% else %}
                    true
                {% endif %} as {{ property }}_changed,
            {% endfor %}
            case
                when
                    with_keys.properties_key != old.properties_key
                    or old.properties_key is null
                    then current_timestamp
                else old.updated_at
            end as updated_at
        from
            with_keys
            left join {{ this }} as old
                on with_keys.user_profile_organization_key = old.user_profile_organization_key
            left join existing_users
                on with_keys.user_id = existing_users.user_id

    {% else %}
        select
            *,
            'New User' as change_type,
            {% for property in properties %}
                False as {{ property }}_changed,
            {% endfor %}
            current_timestamp as updated_at
        from
            with_keys
    {% endif %}
)

select * from final
