-- int_deel_engage_pto_users.sql

{{ config(
    materialized = 'table',
    schema = 'deel_pto',
    tags = ['hourly']
) }}


with final as (
    select
        prof.engage_ninja_profile_id,
        bp.profile_id,
        prof.first_name,
        prof.last_name,
        u.email as engage_email,
        hp.hris_profile_oid,
        hp.user_id,
        hp.work_email,
        hp.email,
        prof.engage_profile_created_at
    from
        {{ ref('stg_roots_engage_ninja__profile') }} as prof
        left join {{ ref('stg_roots_engage_ninja__user') }} as u
            on prof.user_id = u.engage_ninja_user_id
        left join {{ ref('stg_deel_public__hris_profiles') }} as hp
            on coalesce(hp.work_email, hp.email) = u.email
        left join {{ ref ('stg_deel_public__profile') }} as bp
            on hp.user_id = bp.user_id
    where
        prof.company_id = 1169
        and u.email is not null
        and prof.is_authorized = true
)

select *
from final
where hris_profile_oid is not null and profile_id is not null
qualify row_number() over (partition by engage_email order by engage_profile_created_at desc) = 1
