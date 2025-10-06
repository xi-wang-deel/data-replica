-- fact_demo_accounts

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['bi_daily']
) }}


with events as (

    select
        *,
        nullif(
            array_to_string(
                array_sort(
                    array_construct_compact(
                        case when is_hris_enabled then 'HRIS' end,
                        case when is_peo_enabled then 'PEO' end,
                        case when is_analytics_enabled then 'Analytics' end,
                        case when is_deel_it_enabled then 'Deel IT' end,
                        case when is_deel_engage_enabled then 'Deel Engage' end,
                        case when is_plugins_enabled then 'Plugins' end,
                        case when is_vms_enabled then 'Deel Talent' end,
                        case when is_compensation_management_enabled then 'Compensation Management' end,
                        case when is_payroll_connect_enabled then 'Payroll Connect' end,
                        case when is_global_payroll_enabled then 'Global Payroll' end,
                        case when is_mobility_enabled then 'Mobility' end,
                        case when is_workflow_automation_enabled then 'Workflow Automation' end,
                        case when is_global_payroll_customized then 'Global Payroll Customized' end
                    )
                ),
                ', '
            ),
            ''
        ) as product_combinations
    from {{ ref('stg_deel_public__fake_account_details') }}

),

final as (

    select
        unique_key,
        organization_id,
        fake_profile_id,
        started_by_user_id,
        acquired_by_user_id,
        salesforce_opportunity_id,

        account_status,
        started_by,
        demo_email,
        organization_name,
        account_type,
        usage_type,
        product_combinations,
        gp_countries,
        gp_pay_through_deel_countries,

        account_creation_duration_in_minutes,

        is_account_generated,
        is_error,
        is_analytics_enabled,
        is_deel_it_enabled,
        is_vms_enabled,
        is_plugins_enabled,
        is_deel_engage_enabled,
        is_compensation_management_enabled,
        is_global_payroll_enabled,
        is_payroll_connect_enabled,
        is_hris_enabled,
        is_peo_enabled,
        is_mobility_enabled,
        is_workflow_automation_enabled,
        is_prevent_account_deletion_enabled,
        is_global_payroll_customized,
        is_contractor_settings_customized,
        is_eor_settings_customized,

        created_at,
        updated_at,
        started_at,
        finished_at as completed_at,
        acquired_at,

        options_object

    from events
)

select *
from final
