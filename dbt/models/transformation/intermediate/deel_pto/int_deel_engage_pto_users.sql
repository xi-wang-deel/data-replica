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
        prof.hris_id,
        hp.oid,
        hp.user_id,
        hp.work_email,
        hp.email,
        prof.engage_profile_created_at
    from
        {{ ref('stg_roots_engage_ninja__profile') }} as prof
        left join {{ ref('stg_deel_public__hris_profiles') }} as hp
            on coalesce(hp.work_email, hp.email) = prof.hris_id
        left join {{ ref ('stg_deel_public__profile') }} as bp
            on bp.user_id = hp.user_id
    where
        prof.company_id = 1169
        and prof.hris_id is not null
        and prof.hris_id like ('%@%')
        and prof.is_authorized = TRUE
)

select *
from final
where oid is not null and profile_id is not null
qualify row_number() over (partition by hris_id order by engage_profile_created_at desc) = 1
