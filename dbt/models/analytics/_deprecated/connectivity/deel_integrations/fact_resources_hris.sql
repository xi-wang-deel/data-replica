{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"],
    enabled = false
) }}

-- DEPRECATED: DO NOT USE!
with current_resources as (
    select *
    from {{ ref('stg_deel_hr__resources') }}
),

hris_integrations as (
    select *
    from {{ ref('int_hr_integrations') }}
    where category = 'hris'
),

integration_time_offs as (
    select *
    from {{ ref('int_eor_time_offs_time_off_resources_joined') }}
    where is_via_integration = true
),

final as (
    select distinct
        -- Primary key
        current_resources.resource_id,

        -- Foreign keys
        hris_integrations.organization_id,
        current_resources.integration_id,

        -- Strings
        current_resources.type as resource_type,
        hris_integrations.type as integration_type,
        case
            when hris_integrations.type = 'bamboohr'
                then (
                    case
                        when current_resources.type in ('employee', 'gp_employee')
                            then 'profile_creator'
                        when current_resources.type in ('employment_status', 'compensation', 'job_information', 'jobinformation')
                            then 'job_info_updater'
                        when
                            current_resources.type in (
                                'compliance_document', 'contract_document', 'dpa_contract', 'eor_amendment', 'equipment_contract',
                                'file', 'identification_document', 'payslip'
                            )
                            then 'documents'
                        when current_resources.type in ('draft_contract')
                            then 'eor_onboarding'
                        when current_resources.type in ('time_off', 'gp_time_off')
                            then 'time_off'
                    end
                )
        end as plugin_module,

        -- Numerics
        sum(integration_time_offs.days_used) over (partition by integration_time_offs.resource_id) as time_off_amount,

        -- Booleans
        current_resources.is_synced as is_synced_now,
        current_resources._fivetran_deleted as is_deleted,
        iff(contains(current_resources.type, 'gp'), true, false) as is_gp_resource,

        -- Dates
        -- Timestamps
        current_resources.created_at
    from current_resources
        left join hris_integrations
            on current_resources.integration_id = hris_integrations.integration_id
        left join integration_time_offs
            on current_resources.resource_id = integration_time_offs.resource_id
)

select *
from final
