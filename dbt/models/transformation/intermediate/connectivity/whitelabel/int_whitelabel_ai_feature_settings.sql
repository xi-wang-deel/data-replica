-- int_whitelabel_ai_feature_settings.sql

{{
  config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['bi_daily'],
  )
}}

with orgs_enabled_wl as (

    select
        organization_id,
        whitelabel_setting_id
    from {{ ref('stg_deel_public__whitelabel_settings') }}
    where is_whitelabel_disabled = false

),

features as (

    select feature_id
    from {{ ref('stg_deel_public__whitelabel_feature_names') }}
    where feature_name = 'deel_ai'

),

feature_settings as (

    select
        feature_id,
        whitelabel_setting_id,
        profile_type,
        is_enabled,
        feature_setting_updated_at
    from {{ ref('stg_deel_public__whitelabel_features') }}

),

final as (

    select
        orgs_enabled_wl.organization_id,
        orgs_enabled_wl.whitelabel_setting_id,

        boolor_agg(feature_settings.is_enabled) as is_ai_enabled,

        nullif(
            array_to_string(
                array_compact(
                    array_agg(case when feature_settings.is_enabled then feature_settings.profile_type end)
                    within group (order by feature_settings.profile_type)
                ),
                ', '
            ),
            ''
        ) as profile_types_ai_enabled,

        nullif(
            array_to_string(
                array_compact(
                    array_agg(case when not feature_settings.is_enabled then feature_settings.profile_type end)
                    within group (order by feature_settings.profile_type)
                ),
                ', '
            ),
            ''
        ) as profile_types_ai_disabled,

        array_agg(
            object_construct(
                'user_type', feature_settings.profile_type,
                'is_enabled', feature_settings.is_enabled,
                'setting_updated_at', feature_settings.feature_setting_updated_at
            )
        ) as deel_ai_settings

    from orgs_enabled_wl
        left join feature_settings on orgs_enabled_wl.whitelabel_setting_id = feature_settings.whitelabel_setting_id
        inner join features on feature_settings.feature_id = features.feature_id
    group by 1, 2

)

select *
from final
