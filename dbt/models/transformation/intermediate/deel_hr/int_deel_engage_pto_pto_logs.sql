-- int_deel_engage_pto_pto_logs.sql

{{ config(
    materialized = 'table',
    schema = 'deel_hr',
    tags = ['hourly']
) }}

with deel_pto_requests as (
    select
        u.engage_ninja_profile_id,
        pr.engage_ninja_pto_request_id,
        u.profile_id,
        u.engage_email as employee_deel_email
    from
        {{ ref('int_deel_engage_pto_users') }} as u
        left join {{ ref('stg_roots_engage_ninja__pto_request') }} as pr
            on pr.profile_id = u.engage_ninja_profile_id
    where pr.engage_ninja_pto_request_id is not null
),

final as (
    select
        pd.engage_ninja_pto_day_id,
        dpr.engage_ninja_profile_id,
        dpr.engage_ninja_pto_request_id,
        dpr.profile_id,
        dpr.employee_deel_email,
        ot.name,
        ot.is_public_holiday,
        ot.is_pto,
        pd.pto_date,
        dayname(pd.pto_date) as day_name,
        pd.hours,
        pd.local_timezone
    from
        deel_pto_requests as dpr
        left join {{ ref('stg_roots_engage_ninja__pto_day') }} as pd
            on pd.engage_ninja_pto_request_id = dpr.engage_ninja_pto_request_id
        left join {{ ref('stg_roots_engage_ninja__pto_request') }} as pr
            on pr.engage_ninja_pto_request_id = pd.engage_ninja_pto_request_id
        left join {{ ref('stg_roots_engage_ninja__ooo_type') }} as ot
            on ot.engage_ninja_ooo_type_id = pr.ooo_type_id
    where pr.status = 'AP'
)

select *
from final
