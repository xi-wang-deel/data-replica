-- dim_deel_profile.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people'],
    )
}}

with profile_ids as ( -- union distinct profile_ids from deel pto data and internal employees, just to cover bases
    select distinct requestor_profile_id as profile_id
    from {{ ref('int_deel_engage_pto_requests') }}

    union

    select distinct deel_profile_id as profile_id
    from {{ ref('int_deel_employees') }}

),

final as (
    select ip.* rename is_employee as is_worker --noqa
    from {{ ref('int_profile') }} as ip
    where ip.profile_id in (select pi.profile_id from profile_ids as pi)
)

select *
from final
