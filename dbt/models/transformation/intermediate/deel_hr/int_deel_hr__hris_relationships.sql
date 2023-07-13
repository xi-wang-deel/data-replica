-- int_deel_hr__hris_relationships.sql

{{ config(
    materialized = 'table',
    schema = 'deel_hr',
    tags = ['hourly']
) }}

with profiles as (
    select
        profile_id,
        user_id
    from {{ ref('stg_deel_public__profile') }}
    where is_employee = true
),

final as (
    select
        hr.hris_relationship_id,
        hr.hris_relationship_type_id,
        p.profile_id as from_profile_id,
        pt.profile_id as to_profile_id,
        hrt.organization_id,
        hrt.name,
        hr.created_at,
        hr.updated_at
    from
        {{ ref('stg_deel_public__hris_relationships') }} as hr
        left join {{ ref('stg_deel_public__hris_relationship_types') }} as hrt
            on hrt.hris_relationship_type_id = hr.hris_relationship_type_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hp
            on hp.hris_profile_id = hr.from_hris_profile_id
        left join profiles as p
            on p.user_id = hp.user_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hpt
            on hpt.hris_profile_id = hr.to_hris_profile_id
        left join profiles as pt
            on pt.user_id = hpt.user_id
)

select *
from final
