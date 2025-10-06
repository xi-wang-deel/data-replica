-- stg_deel_public__fake_account_details

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['bi_daily']
  )
}}

with filtered as (

    select
        id as unique_key,
        organization_id,
        fake_profile_id,
        started_by_user_id,
        acquired_by as acquired_by_user_id,

        started_by,
        email,
        status,

        started_at,
        finished_at,
        acquired_at,
        created_at,
        updated_at,

        try_parse_json(error_object) as error_object,
        try_parse_json(options) as options_object
    from {{ source('deel_public_stream_demo', 'fake_account_details') }}
    where fake_profile_id is not null

),

final as (

    select
        -- ids
        unique_key,
        organization_id,
        fake_profile_id,
        started_by_user_id,
        acquired_by_user_id,
        options_object:"metadata":"usage":"opportunityId"::varchar as salesforce_opportunity_id,

        -- strings
        status as account_status,
        started_by,
        lower(email) as demo_email,
        options_object:"organizationName"::varchar as organization_name,
        iff(started_by = 'user', 'user-generated', 'system-generated') as account_type,

        options_object:"metadata":"usage":"type"::varchar as usage_type,
        nullif(array_to_string(options_object:"gpCountries", ', '), '') as gp_countries,
        nullif(array_to_string(options_object:"gpPayThroughDeelCountries", ', '), '') as gp_pay_through_deel_countries,

        -- numerics
        case
            when finished_at is not null and status in ('ready', 'acquired')
                then datediff('second', started_at, finished_at) / 60.0
        end as account_creation_duration_in_minutes,

        -- booleans
        status in ('ready', 'acquired') as is_account_generated,
        status = 'failed' as is_error,

        -- product flags
        coalesce(options_object:"addGpContract"::boolean, false) as is_global_payroll_enabled,
        coalesce(options_object:"addHris"::boolean, false) as is_hris_enabled,
        coalesce(options_object:"addPEO"::boolean, false) as is_peo_enabled,
        coalesce(options_object:"addWorkflowAutomation"::boolean, false) as is_workflow_automation_enabled,
        coalesce(options_object:"addMobility"::boolean, false) as is_mobility_enabled,
        coalesce(options_object:"enableAnalytics"::boolean, false) as is_analytics_enabled,
        coalesce(options_object:"enableCompManagement"::boolean, false) as is_compensation_management_enabled,
        coalesce(options_object:"enableDeelEngage"::boolean, false) as is_deel_engage_enabled,
        coalesce(options_object:"enableDeelIT"::boolean, false) as is_deel_it_enabled,
        coalesce(options_object:"enablePlugins"::boolean, false) as is_plugins_enabled,
        coalesce(options_object:"enableVMS"::boolean, false) as is_vms_enabled,

        (
            array_size(coalesce(options_object:"softGp":"countriesForV1", array_construct())) > 0
            or array_size(coalesce(options_object:"softGp":"countriesForV1WithTreasury", array_construct())) > 0
            or array_size(coalesce(options_object:"softGp":"countriesForV2", array_construct())) > 0
            or array_size(coalesce(options_object:"softGp":"countriesForV2WithSftp", array_construct())) > 0
        ) as is_payroll_connect_enabled,

        -- account settings flags
        coalesce(options_object:"preventDeletion"::boolean, false) as is_prevent_account_deletion_enabled,
        coalesce(options_object:"useCustomGlobalPayrollSettings"::boolean, false) as is_global_payroll_customized,
        coalesce(options_object:"eorAndContractors"."contractorRandomPeople" > 0, false) as is_contractor_settings_customized,
        coalesce(array_size(options_object:"eorContracts") > 0, false) as is_eor_settings_customized,

        -- timestamps
        created_at,
        updated_at,
        started_at,
        finished_at,
        acquired_at,

        -- semi-structured
        options_object

    from filtered

)

select *
from final
