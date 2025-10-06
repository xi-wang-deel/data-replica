-- fact_demo_account_events.sql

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
                        case when is_hris_enabled = true then 'HRIS' end,
                        case when is_peo_enabled = true then 'PEO' end,
                        case when is_analytics_enabled = true then 'Analytics' end,
                        case when is_deel_it_enabled = true then 'Deel IT' end,
                        case when is_deel_engage_enabled = true then 'Deel Engage' end,
                        case when is_plugins_enabled = true then 'Plugins' end,
                        case when is_vms_enabled = true then 'Deel Talent' end,
                        case when is_compensation_management_enabled = true then 'Compensation Management' end,
                        case when is_payroll_connect_enabled = true then 'Payroll Connect' end,
                        case when is_global_payroll_enabled = true then 'GP Contract' end,
                        case when is_mobility_enabled = true then 'Mobility' end,
                        case when is_workflow_automation_enabled = true then 'Workflow Automation' end,
                        case when is_global_payroll_customized = true then 'Global Payroll' end
                    )
                ),
                ', '
            ),
            ''
        ) as product_combinations
    from {{ ref('stg_datadog__deel_demo_api_logs') }}

),

deduped_starts as (

    select
        demo_email,
        min(started_at) as first_started_at  -- Ignore retries, only take the first start
    from events
    where started_at is not null
    group by 1

),

flattened_gp_countries as (

    select
        e.unique_key,
        listagg(fc.value::string, ', ') within group (order by fc.value::string) as gp_countries
    from events as e,
        lateral flatten(input => e.gp_countries) as fc
    group by 1

),

flattened_gp_pay_countries as (

    select
        e.unique_key,
        listagg(fp.value::string, ', ') within group (order by fp.value::string) as gp_pay_through_deel_countries
    from events as e,
        lateral flatten(input => e.gp_pay_through_deel_countries) as fp
    group by 1

),


final as (

    select
        events.unique_key,
        events.request_id,
        events.salesforce_opportunity_id,
        events.log_level,
        events.log_message,
        events.demo_email,
        events.user_email,
        events.client_first_name,
        events.client_last_name,
        events.organization_name,
        events.account_type,
        events.usage_type,
        events.product_combinations,
        flattened_gp_countries.gp_countries,
        flattened_gp_pay_countries.gp_pay_through_deel_countries,

        events.account_creation_duration_in_minutes,

        events.is_account_generated,
        events.is_error,
        events.is_analytics_enabled,
        events.is_deel_it_enabled,
        events.is_vms_enabled,
        events.is_plugins_enabled,
        events.is_deel_engage_enabled,
        events.is_compensation_management_enabled,
        events.is_global_payroll_enabled,
        events.is_payroll_connect_enabled,
        events.is_hris_enabled,
        events.is_peo_enabled,
        events.is_mobility_enabled,
        events.is_workflow_automation_enabled,
        events.is_prevent_account_deletion_enabled,
        events.is_global_payroll_customized,
        events.is_contractor_settings_customized,
        events.is_eor_settings_customized,

        events.log_saved_at,
        events.completed_at,
        case when events.log_message like 'Demo: Starting%' then deduped_starts.first_started_at end as started_at -- keep `started_at` once per `demo_email`

    from events
        left join deduped_starts
            on events.demo_email = deduped_starts.demo_email
        left join flattened_gp_countries on events.unique_key = flattened_gp_countries.unique_key
        left join flattened_gp_pay_countries on events.unique_key = flattened_gp_pay_countries.unique_key

)

select *
from final
