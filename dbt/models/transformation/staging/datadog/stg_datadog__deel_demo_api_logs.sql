-- stg_datadog__deel_demo_api_logs.sql

{{ config(
    materialized = 'view',
    schema = 'datadog',
    tags = ['bi_daily']
) }}

with final as (

    select
        -- IDs
        log_record:"requestId"::string as request_id,
        log_record:"opt"."metadata"."usage"."opportunityId"::string as salesforce_opportunity_id,

        -- Strings
        lower(log_record:"level"::string) as log_level,
        log_record:"message"::string as log_message,
        log_record:"opt"."email"::string as demo_email,
        log_record:"opt"."creator"."email"::string as user_email,
        log_record:"opt"."clientFirstName"::string as client_first_name,
        log_record:"opt"."clientLastName"::string as client_last_name,
        log_record:"opt"."organizationName"::string as organization_name,
        iff(user_email = 'deel@letsdeel.co', 'system-generated', 'user-generated') as account_type,
        log_record:"opt"."metadata"."usage"."type"::string as usage_type,

        -- Numerics
        case when lower(log_message) like '%new fake account successfully generated%' then log_record:"durationInMinutes"::float end
            as account_creation_duration_in_minutes,

        -- Booleans
        lower(log_message) like '%new fake account successfully generated%' as is_account_generated,
        log_level = 'error' and lower(log_message) in ('fake account generation error', 'profile already exists') as is_error,
        coalesce(log_record:"opt"."enableAnalytics"::boolean, false) as is_analytics_enabled,
        coalesce(log_record:"opt"."enableDeelIT"::boolean, false) as is_deel_it_enabled,
        coalesce(log_record:"opt"."enableVMS"::boolean, false) as is_vms_enabled,
        coalesce(log_record:"opt"."enablePlugins"::boolean, false) as is_plugins_enabled,
        coalesce(log_record:"opt"."enableDeelEngage"::boolean, false) as is_deel_engage_enabled,
        coalesce(log_record:"opt"."enableCompManagement"::boolean, false) as is_compensation_management_enabled,
        coalesce(log_record:"opt"."useCustomSoftGpSettings"::boolean, false) as is_payroll_connect_enabled,
        coalesce(log_record:"opt"."addGpContract"::boolean, false) as is_global_payroll_enabled,
        coalesce(log_record:"opt"."addHris"::boolean, false) as is_hris_enabled,
        coalesce(log_record:"opt"."addPEO"::boolean, false) as is_peo_enabled,
        coalesce(log_record:"opt"."addMobility"::boolean, false) as is_mobility_enabled,
        coalesce(log_record:"opt"."addWorkflowAutomation"::boolean, false) as is_workflow_automation_enabled,
        coalesce(log_record:"opt"."preventDeletion"::boolean, false) as is_prevent_account_deletion_enabled,
        coalesce(log_record:"opt"."useCustomGlobalPayrollSettings"::boolean, false) as is_global_payroll_customized,
        coalesce(log_record:"opt"."eorAndContractors"."contractorRandomPeople" > 0, false) as is_contractor_settings_customized,
        coalesce(array_size(log_record:"opt"."eorContracts") > 0, false) as is_eor_settings_customized,

        -- Timestamps
        to_timestamp_ntz(log_record:"time"::number / 1000) as log_saved_at,
        case when log_message like 'Demo: Starting%' then log_saved_at end as started_at,
        case when log_message like 'New fake account successfully generated%' then log_saved_at end as completed_at,
        _ingestion_timestamp as row_synced_at,

        -- Semi-structured Data
        log_record,
        log_record:"opt"."gpCountries" as gp_countries,
        log_record:"opt"."gpPayThroughDeelCountries" as gp_pay_through_deel_countries

    from {{ source('data_dog', 'deel_demo_api_logs') }}

)

select
    {{ dbt_utils.generate_surrogate_key(['request_id', 'log_message', 'log_saved_at']) }} as unique_key,
    *
from final
qualify row_number() over (partition by unique_key order by row_synced_at desc) = 1 -- deduping one row
