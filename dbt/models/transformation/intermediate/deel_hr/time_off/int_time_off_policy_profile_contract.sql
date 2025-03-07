-- int_time_off_policy_profile_contract

{{
  config(
    materialized = 'table',
    schema = 'deel_hr',
    tags = ['hourly']
  )
}}


with final as (
    select
        pp.policy_profile_id,
        pp.time_off_employment_id,
        pp.time_off_profile_id,
        pp.organization_id,
        pp.policy_id,
        p.hris_profile_id as hris_profile_oid,
        e.contract_id as contract_oid,
        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        pp.created_at,
        pp.updated_at

    from {{ ref('stg_deel_time_off__policy_profiles') }} as pp
        left join {{ ref('stg_deel_time_off__employments') }} as e
            on
                pp.time_off_employment_id = e.time_off_employment_id
        left join {{ ref('stg_deel_time_off__profiles') }} as p
            on
                pp.time_off_profile_id = p.time_off_profile_id
)

select
    {{ dbt_utils.generate_surrogate_key(['policy_profile_id', 'contract_oid']) }} as policy_profile_contract_id,
    *
from final
