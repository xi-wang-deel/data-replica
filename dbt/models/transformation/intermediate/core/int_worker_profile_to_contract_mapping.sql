-- int_worker_profile_to_contract_mapping

{{ config(
    materialized = 'table',
    schema = 'core',
    tags = ['bi_daily', 'core']
) }}


-- Select all types of worker profiles (ic, eor, hris, global payroll, peo)
with worker_profiles as (
    select
        *
        exclude (profile_type),
        -- creating a worker_profile_type as it takes 2 steps to get the eor worker profiles and this is causing misconceptions
        -- (profile_type = contractor and is_employee = true)
        iff(is_employee, 'employee', profile_type) as worker_profile_type
    from
        {{ ref('stg_deel_public__profile') }}
    where profile_type in ('contractor', 'direct_employee', 'hris_direct_employee', 'peo_employee')
),

-- Mapping eor contracts to eor employee agreemenst in order to get the worker profiles for eor contracts.
eor_worker_profiles as (
    select
        profile.*,
        c.contract_id,
        c.contract_type_main
    from worker_profiles as profile
        left join {{ ref('stg_deel_public__eor_contracts') }} as eor2
            on profile.profile_id = eor2.employee_profile_id
        left join {{ ref('stg_deel_public__eor_contracts') }} as eor
            on eor2.employee_contract_id = eor.employee_contract_id
        left join {{ ref('stg_deel_public__contract') }} as c
            on eor.contract_id = c.contract_id
    where c.contract_type_main = 'eor' and profile.worker_profile_type = 'employee'
),

-- getting all other worker profiles
other_worker_profiles as (
    select
        profile.*,
        c.contract_id,
        c.contract_type_main
    from worker_profiles as profile
        left join {{ ref('stg_deel_public__contract') }} as c
            on c.contractor_profile_id = profile.profile_id
    where c.contract_type_main != 'eor' --and profile.worker_profile_type != 'employee'
),

email_onboarded as (
    select
        profile_id,
        max(case when current_step = 'ONBOARDING_COMPLETED' then current_step_completed_at end) as email_onboarded_at
    from {{ ref('int_signup_and_onboarding') }}
    where
        current_step_completed_at is not null
    group by 1
),

-- merging all worker profiles
all_worker_profiles as (
    select *
    from other_worker_profiles
    union all
    select *
    from eor_worker_profiles
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['p.profile_id', 'p.contract_id']) }} as unique_key,
        p.*,
        eo.email_onboarded_at
    from all_worker_profiles as p
        left join email_onboarded as eo
            on p.profile_id = eo.profile_id
)

select *
from final
