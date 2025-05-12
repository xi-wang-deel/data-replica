-- int_deel_hr_custom_field_usage.sql

{{
  config(
    materialized = 'table',
    unique_key = 'deel_hr_custom_usage_id',
    schema = 'deel_hr',
    tags = ['deel_hr', 'hourly']
    )
}}


with hris_worker_types as (
    select
        hp.hris_profile_id,
        hp.user_id,
        bp.profile_id,
        bp.profile_type as worker_type
    from
        {{ ref('stg_deel_public__hris_profiles') }} as hp
        left join {{ ref('stg_deel_public__profile') }} as bp
            on hp.user_id = bp.user_id
),

final as (
    select distinct
        {{ dbt_utils.generate_surrogate_key(['cf.custom_field_id', 'hp.hris_profile_id', 'cf.organization_id', 'ccf.contract_id']) }}
            as deel_hr_custom_usage_id,
        cf.custom_field_id,
        cf.team_id,
        cf.field_placement,
        hp.hris_profile_id,
        hwt.profile_id,
        cf.organization_id,
        ccf.contract_id,
        case
            when hp.hris_profile_id is not null then 'hris_profile_field'
            when ccf.contract_id is not null then 'contract_field'
            else 'regular_custom_field'
        end as type,
        cfc.country_code,
        hwt.worker_type,
        cf.name as field_name,
        cf.type as field_type,
        cf.default_value,
        cf.provided_by_client_or_worker,
        cf.is_required,
        cf.is_enabled,
        cf.is_sensitive,
        cf.only_for_worker_types,
        cf.group_permission_set,
        cf.data_change_approval_policy_id,
        coalesce(hp.value, ccf.value) as field_value,
        coalesce(hp.created_at, ccf.created_at) as value_created_at,
        coalesce(cfc.custom_field_id is not null, false) as is_country_specific_field,
        coalesce(hp.hris_profile_id, c.hris_profile_id) as custom_field_worker_hris_profile_id,
        cf.created_at as custom_field_created_at,
        cf.updated_at as custom_field_updated_at,
        cf.deleted_at as custom_field_deleted_at
    from
        {{ ref('stg_deel_public__custom_fields') }} as cf
        left join {{ ref('stg_deel_public__hris_profile_custom_fields') }} as hp
            on cf.custom_field_id = hp.custom_field_id
        left join {{ ref('stg_deel_public__contract_custom_fields') }} as ccf
            on cf.custom_field_id = ccf.custom_field_id
        left join {{ ref('stg_deel_public__custom_fields_countries') }} as cfc
            on cf.custom_field_id = cfc.custom_field_id
        left join hris_worker_types as hwt
            on hp.hris_profile_id = hwt.hris_profile_id
        left join {{ ref('int_contracts') }} as c
            on ccf.contract_id = c.contract_id
)

select *
from final
qualify row_number() over (partition by deel_hr_custom_usage_id order by custom_field_updated_at desc) = 1
