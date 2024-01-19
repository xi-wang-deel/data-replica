-- dim_legal_entity.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform']
) }}

with gp_integrations as (
    select
        hi.integration_id,
        pay_groups_mapping.value:legalEntityId as legal_entity_id,
        hi.settings['onboardingGPPlugin']['isEnabled']::boolean as is_gp_plugin_enabled,
        min(iff(is_gp_plugin_enabled = true, hi.created_at, null)) over (partition by legal_entity_id) as gp_plugin_enabled_at
    from {{ ref('int_hr_integrations') }} as hi,
        table(flatten(input => parse_json(hi.settings['onboardingGPPlugin']['payGroupsMapping']), outer => true)) as pay_groups_mapping
    where legal_entity_id is not null
    qualify row_number() over (partition by legal_entity_id order by hi.created_at desc) = 1
),

final as (
    select
        le.legal_entity_id,
        le.organization_id,
        le.name as legal_entity_name,
        le.legal_type,
        le.entity_type,
        le.registration_number,
        le.vat_id,
        le.is_deel_shield,
        le.country_code,
        le.province,
        le.city,
        le.street,
        le.zip,
        le.phone as phone_number,
        le.payment_method,
        le.was_onboarded_with_existing_payroll_provider,
        coalesce(les.legal_entity_setting_id is not null, false) as has_allowed_gp_employee_app_access,
        le.is_gp_expenses_enabled,
        coalesce(gi.is_gp_plugin_enabled, false) as is_gp_plugin_enabled,
        gi.gp_plugin_enabled_at,
        le.created_at,
        le.updated_at,
        le.deleted_at,
        row_number() over (partition by le.organization_id order by le.created_at) as sequence_number_of_entity_per_org
    from
        {{ ref('stg_deel_public__legal_entities') }} as le
        left join gp_integrations as gi
            on le.legal_entity_id = gi.legal_entity_id
        left join {{ ref('stg_deel_public__legal_entity_settings') }} as les
            on
                le.legal_entity_id = les.legal_entity_id
                and les.key = 'ALLOW_GP_EMPLOYEE_APP_ACCESS' -- add filter to avoid duplicates, a second key value was added on 1/16/24
)

select *
from final
