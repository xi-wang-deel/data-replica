-- fact_integration_monthly_activity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'connectivity',
    tags = ['bi_daily']
) }}

with integration_activity as (

    select *
    from {{ ref('int_integration_monthly_activity') }}

),

integration_won_arr_monthly as (

    select
        integration_id,
        activity_month,
        organization_id,
        enabled_closed_won_arr
    from {{ ref('int_integration_closed_won_arr_monthly') }}

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key([
            'integration_activity.activity_month',
            'integration_activity.organization_id', 
            'integration_activity.integration_id'
        ]) }} as pk,
        integration_activity.integration_id,
        integration_activity.organization_id,
        integration_activity.integration_name,
        integration_activity.integration_category,
        integration_activity.integration_built_by,
        integration_activity.integration_managed_by,
        integration_activity.build_method,
        integration_activity.is_active,
        integration_activity.is_sync_based_integration,
        integration_activity.is_hris_gp_synced,
        integration_activity.is_hris_non_gp_synced,
        integration_activity.is_accounting_integration_churned,
        integration_activity.is_accounting_integration_reactivated,
        integration_activity.activity_month,
        integration_activity.monthly_first_sync_date,
        integration_activity.first_active_month,
        integration_activity.last_active_month,
        integration_activity.accounting_integration_churned_month,
        integration_activity.deleted_month,
        integration_won_arr_monthly.enabled_closed_won_arr

    from integration_activity
        left join integration_won_arr_monthly
            on
                integration_activity.integration_id
                = integration_won_arr_monthly.integration_id
                and
                integration_activity.activity_month
                = integration_won_arr_monthly.activity_month
                and
                integration_activity.organization_id
                = integration_won_arr_monthly.organization_id

)

select *
from final
