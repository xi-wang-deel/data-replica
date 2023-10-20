-- fact_braze_organizations.sql

{{ config(
    materialized = 'incremental',
    unique_key = 'organization_id',
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = 'braze_cloud_ingestion',
    tags = ['daily']
) }}

with organizations as (
    select * from {{ ref('dim_organization') }}
),

base_contracts as (
    select * from {{ ref('fact_contracts') }}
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
    from {{ ref('salesforce_accounts') }}
),

salesforce_opportunities as (
    select *
    from {{ ref('salesforce_opportunities') }}
),

salesforce_contacts as (
    select *
    from {{ ref('salesforce_contacts') }}
),

contracts as (
    select
        organization_id,
        max(case
            when
                is_contract_currently_active_now
                and contract_type = 'pay_as_you_go_time_based'
                then created_at
        end) as first_contractor_start_date,
        min(case
            when
                is_shielded
                and contract_type = 'pay_as_you_go_time_based'
                and is_contract_currently_active_now
                then created_at
        end) as first_shield_contractor_start_date,
        max(case when contract_type = 'eor' and is_contract_currently_active_now then 1 end) as has_active_eor,
        count(case
            when
                contract_type = 'eor'
                and created_at > current_date - 30 then 1
        end) as num_eors_last_30_days
    from base_contracts
    group by 1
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
        salesforce_accounts.owned_entities,
        max(salesforce_opportunities.stage_name_ordered) as max_stage_name,
        max(salesforce_contacts.contact_email) as main_poc_contact_email
    from
        salesforce_accounts
        left join salesforce_opportunities
            on
                salesforce_accounts.account_id = salesforce_opportunities.account_id
                and salesforce_opportunities.onboarding_journey_types = 'Deel HR - Drip Campaign'
                and salesforce_opportunities.stage_name = 'Onboarding'
        left join salesforce_contacts
            on salesforce_opportunities.main_poc_contact_id = salesforce_contacts.contact_id
    group by 1, 2, 3
),

new_properties as (
    select
        -- IDs
        organizations.organization_id,
        organizations.poc_profile_id,

        -- Strings
        organizations.poc_email,
        organizations.poc_first_name,
        organizations.poc_last_name,
        -- department,
        salesforce.salesforce_account_name,
        split_part(organizations.company_size_segment, ': ', 2) as company_size,
        split_part(organizations.company_size_segment, ': ', 1) as company_segment,
        organizations.cs_customer_tier,
        salesforce.owned_entities,
        salesforce.max_stage_name,
        salesforce.main_poc_contact_email,

        -- Numerics
        contracts.num_eors_last_30_days,
        eors_by_country.max_num_eors_by_country,

        -- Booleans
        time_off_requests.organization_id is not null as has_had_timeoff_request,
        workflows.organization_id is not null as has_used_workflows,
        organizations.deel_hr_enabled,
        contracts.has_active_eor = 1 as has_active_eor,

        -- Dates
        contracts.first_contractor_start_date,
        contracts.first_shield_contractor_start_date

    from organizations
        left join contracts
            on organizations.organization_id = contracts.organization_id
        left join eors_by_country
            on organizations.organization_id = eors_by_country.organization_id
        left join time_off_requests
            on organizations.organization_id = time_off_requests.organization_id
        left join workflows
            on organizations.organization_id = workflows.organization_id
        left join salesforce
            on organizations.organization_id = salesforce.organization_id
),

with_key as (
    select
        *,
        {{ dbt_utils.surrogate_key([
            'poc_profile_id',
            'poc_email',
            'poc_first_name',
            'poc_last_name',
            'salesforce_account_name',
            'company_size',
            'company_segment',
            'cs_customer_tier',
            'owned_entities',
            'max_stage_name',
            'main_poc_contact_email',
            'max_num_eors_by_country',
            'num_eors_last_30_days',
            'has_had_timeoff_request',
            'has_used_workflows',
            'deel_hr_enabled',
            'has_active_eor',
            'first_contractor_start_date',
            'first_shield_contractor_start_date'
        ]) }} as properties_key
    from new_properties
),

final as (
    {% if is_incremental() %}
        select
            with_key.*,
            case
                when with_key.properties_key = oldie.properties_key
                    then oldie.updated_at
                else current_timestamp
            end as updated_at
        from
            with_key
            left join {{ this }} as oldie
                on with_key.organization_id = oldie.organization_id
    {% else %}
    select
        *,
        current_timestamp as updated_at
    from
        with_key
    {% endif %}
)

select * from final
