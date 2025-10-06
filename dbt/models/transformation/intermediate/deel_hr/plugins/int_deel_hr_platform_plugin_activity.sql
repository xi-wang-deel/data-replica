-- int_deel_hr_platform_plugin_activity

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'deel_hr',
    tags = ['daily', 'plugins']
  )
}}

with organization_apps as (

    select * from {{ ref('stg_deel_plugins_platform__organization_apps') }} -- no filter to include historical records
),

slack_integration_installations as (

    select * from {{ ref('stg_deel_plugins_platform__integrations') }} -- no filter to include historical records
    where integration_type = 'SLACK'
),

app_names as (

    select * from {{ ref('stg_deel_plugins_platform__apps') }}
),

joined as (

    select
        oa.organization_app_deel_organization_id as organization_id,
        oa.organization_app_app_id as app_id,
        an.app_namespace as app_name,
        oa.organization_app_status as app_status,
        iff(
            oa.organization_app_status = 'ACTIVE', true, false
        ) as is_app_active, -- is_slack_integration_active
        case
            when
                oa.organization_app_status = 'INACTIVE'
                and max(case when oa.organization_app_status = 'ACTIVE' then 1 else 0 end)
                    over (partition by i.integration_deel_organization_id, an.app_id)
                = 1
                then oa.organization_app_updated_at
        end as plugin_end_date, -- uninstalled or deactivated date

        -- platform
        oa.organization_app_parent_app_id as parent_app_id,
        i.integration_status as slack_integration_status,
        iff(
            i.integration_status = 'READY', true, false
        ) as is_slack_integration_installed,
        iff(i.integration_status != 'READY', i.integration_updated_at, null) as slack_integration_deactivated_at,

        -- timestamps
        oa.organization_app_created_at as app_installation_created_at,
        oa.organization_app_updated_at as app_installation_updated_at,
        oa.organization_app_last_permission_update_at as app_installation_last_permission_update_at,
        i.integration_created_at as slack_integration_created_at,
        i.integration_updated_at as slack_integration_updated_at,
        i.integration_activated_at as slack_integration_activated_at,

        -- SCD2 window tracking
        oa.dbt_valid_from as orgapp_valid_from,
        oa.dbt_valid_to as orgapp_valid_to,
        i.dbt_valid_from as slack_integration_valid_from,
        i.dbt_valid_to as slack_integration_valid_to,
        iff(
            oa.dbt_valid_to is null and i.dbt_valid_to is null,
            true, false
        ) as is_current_record,
        greatest(orgapp_valid_from, slack_integration_valid_from) as row_combination_valid_from,
        least({{ coalesce_to_infinity('orgapp_valid_to') }}, {{ coalesce_to_infinity('slack_integration_valid_to') }}) as row_combination_valid_to

    from organization_apps as oa

        inner join slack_integration_installations as i
            on
                oa.organization_app_deel_organization_id = i.integration_deel_organization_id
                and oa.organization_app_parent_app_id = i.integration_app_id
                and oa.dbt_valid_from < {{ coalesce_to_infinity('i.dbt_valid_to') }}
                and i.dbt_valid_from < {{ coalesce_to_infinity('oa.dbt_valid_to') }}

        inner join app_names as an
            on
                oa.organization_app_parent_app_id = an.app_parent_app_id
                and oa.organization_app_app_id = an.app_id
),

final as (

    select
        {{ dbt_utils.generate_surrogate_key([
            'organization_id', 'app_id', 'row_combination_valid_to'
        ]) }} as unique_key,
        *

    from joined

)

select * from final
