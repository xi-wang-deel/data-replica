-- int_deel_engage_deel_org_chart.sql

{{
  config(
    materialized = 'table',
    unique_key = '',
    schema = 'deel_engage',
    tags = ['hourly']
  )
}}

with deel_profiles as (
    select
        engage_org_profile_id,
        external_id as deel_work_email,
        reports_to_id
    from {{ ref('stg_roots_engage_org__profile') }}
    where company_id = '9c944a1b-d86c-4b8f-921a-ee0ebe5525ff'
),

final as (
    select
        f.engage_org_profile_id,
        f.deel_work_email,
        f2.deel_work_email as manager_deel_work_email,
        'direct_manager' as work_relationship
    from
        deel_profiles as f
        left join deel_profiles as f2
            on f.reports_to_id = f2.engage_org_profile_id
    where f.reports_to_id is not null
)

select *
from final
