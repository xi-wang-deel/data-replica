-- int_deel_hr_platform_plugin_installations

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'deel_hr',
    tags = ['hourly', 'plugins'],
    enabled = false
  )
}}

with installations as (

    select * from {{ ref('stg_deel_plugins_platform__integrations') }}
    where integration_type = 'SLACK'
),

organization_apps as (

    select * from {{ ref('stg_deel_plugins_platform__organization_apps') }}
),

app_names as (

    select * from {{ ref('stg_deel_plugins_platform__apps') }}
),

billings as (

    select * from {{ ref('stg_deel_public__engage_billing') }}
),

joined as (

    select
        i.integration_deel_organization_id as organization_id,
        oa.organization_app_status as app_status,
        i.integration_status,
        an.app_name,
        an.app_namespace,
        i.integration_type,
        iff(
            i.integration_status = 'READY', true, false
        ) as is_installed,
        iff(b.platform_enabled, true, false) as is_enabled,
        i.integration_created_at,
        i.integration_updated_at,
        i.integration_activated_at,
        oa.organization_app_created_at,
        oa.organization_app_updated_at

    from installations as i
        left join organization_apps as oa
            on
                i.integration_deel_organization_id = oa.organization_app_deel_organization_id
                and i.integration_app_id = oa.organization_app_parent_app_id
        inner join app_names as an
            on
                oa.organization_app_parent_app_id = an.app_parent_app_id
                and oa.organization_app_app_id = an.app_id
        left join billings as b
            on
                i.integration_deel_organization_id = b.organization_id

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['organization_id', 'app_name']) }} as unique_key,
        *
    from joined

)

select * from final
