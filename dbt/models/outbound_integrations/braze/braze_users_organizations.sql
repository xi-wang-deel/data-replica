-- braze_users.sql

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
    'company_size',  'company_segment', 'account_csm_segment', 'owned_entities', 'max_stage_name',
    'main_poc_contact_email', 'max_num_eors_by_country', 'num_eors_last_30_days', 'has_had_timeoff_request',
    'has_used_workflows', 'deel_hr_enabled', 'has_active_eor', 'first_contractor_start_date',
    'first_shield_contractor_start_date', 'num_active_contracts'] %}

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
),

salesforce_contacts as (
    select *
    from {{ ref('stg_salesforce_deel__contacts') }}
),

contractor_contracts as (
    select
        contractor_profile_id,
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
        max(case
            when
                is_active_now
                and contract_type = 'pay_as_you_go_time_based'
                then created_at
        end) as first_contractor_start_date,
        min(case
            when
                is_shielded
                and contract_type = 'pay_as_you_go_time_based'
                and is_active_now
                then created_at
        end) as first_shield_contractor_start_date,
        max(case when contract_type = 'eor' and is_active_now then 1 end) as has_active_eor,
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
        salesforce_accounts.account_name as salesforce_account_name,
        salesforce_accounts.account_csm_segment,
        salesforce_accounts.owned_entities,
        max(salesforce_opportunities.stage_name_ordered) as max_stage_name,
        max(salesforce_contacts.email) as main_poc_contact_email
    from
        salesforce_accounts
        left join salesforce_opportunities
            on
                salesforce_accounts.account_id = salesforce_opportunities.account_id
                and salesforce_opportunities.onboarding_journey_types = 'Deel HR - Drip Campaign'
                and salesforce_opportunities.stage_name = 'Onboarding'
        left join salesforce_contacts
            on salesforce_opportunities.opportunity_main_poc_contact_id = salesforce_contacts.contact_id
    group by 1, 2, 3, 4
),

organization_properties as (
    select
        -- IDs
        organizations.organization_id,
        organizations.poc_profile_id,
        organizations.poc_email,
        salesforce.salesforce_account_name,
        split_part(organizations.company_size_segment, ': ', 2) as company_size,
        split_part(organizations.company_size_segment, ': ', 1) as company_segment,
        salesforce.owned_entities,
        salesforce.account_csm_segment,
        salesforce.max_stage_name,
        salesforce.main_poc_contact_email,
        organization_contracts.num_eors_last_30_days,
        eors_by_country.max_num_eors_by_country,
        time_off_requests.organization_id is not null as has_had_timeoff_request,
        workflows.organization_id is not null as has_used_workflows,
        organizations.deel_hr_enabled,
        organization_contracts.has_active_eor = 1 as has_active_eor,
        organization_contracts.first_contractor_start_date,
        organization_contracts.first_shield_contractor_start_date

    from organizations
        inner join organization_contracts
            on organizations.organization_id = organization_contracts.organization_id
        left join eors_by_country
            on organizations.organization_id = eors_by_country.organization_id
        left join time_off_requests
            on organizations.organization_id = time_off_requests.organization_id
        left join workflows
            on organizations.organization_id = workflows.organization_id
        left join salesforce
            on organizations.organization_id = salesforce.organization_id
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
        is_eligible_for_advance
    from {{ ref('dim_profile') }}
    where not is_unsubscribed
),

-- One row per user+profile+organization. Note that users can have multiple profiles in an org, and the same profile ID
-- can belong to multiple orgs, but the combination of all three IDs will always be unique. We use COALESCE to set
-- default values to be able to distinguish between:
-- - Properties that are NULL because they have not changed since the last sync (we don't want to export those)
-- - Properties that have changed from having a value to being NULL (we do want to export those)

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
        coalesce(profiles.is_eligible_for_advance, false) as is_eligible_for_advance,
        coalesce(organization_properties.salesforce_account_name, '') as salesforce_account_name,
        coalesce(organization_properties.company_size, '') as company_size,
        coalesce(organization_properties.company_segment, '') as company_segment,
        coalesce(organization_properties.account_csm_segment, '') as account_csm_segment,
        coalesce(organization_properties.owned_entities, '') as owned_entities,
        coalesce(organization_properties.max_stage_name, '') as max_stage_name,
        coalesce(organization_properties.main_poc_contact_email, '') as main_poc_contact_email,
        coalesce(organization_properties.num_eors_last_30_days, 0) as num_eors_last_30_days,
        coalesce(organization_properties.max_num_eors_by_country, 0) as max_num_eors_by_country,
        coalesce(contractor_contracts.num_active_contracts, 0) as num_active_contracts,
        coalesce(organization_properties.has_had_timeoff_request, false) as has_had_timeoff_request,
        coalesce(organization_properties.has_used_workflows, false) as has_used_workflows,
        coalesce(organization_properties.deel_hr_enabled, false) as deel_hr_enabled,
        coalesce(organization_properties.has_active_eor, false) as has_active_eor,
        organization_properties.first_contractor_start_date as first_contractor_start_date,
        organization_properties.first_shield_contractor_start_date as first_shield_contractor_start_date,
        organization_properties.poc_profile_id is not null as is_main_poc
    from
        profiles
        left join roles
            on profiles.profile_id = roles.profile_id
        left join organization_properties
            on
                roles.organization_id = organization_properties.organization_id
                and profiles.profile_id = organization_properties.poc_profile_id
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

-- Collect users that have already exist on Braze, possibly with other organizations
existing_users as (
    select distinct user_id
    from {{ this }}
),

-- Compare all newly extracted values (in with_keys) to the last version of the table (old). For all properties X that
-- have changed, we set a boolean value X_changed, to be used for building the JSON in the next step (in braze_users).
-- We update the 'updated_at' field only for users whose properties have changed since the last sync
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
                with_keys.{{ property }} != old.{{ property }}
                or old.{{ property }} is null as {{ property }}_changed,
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
