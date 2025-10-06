-- int_eor_onboarding_obstacle_flags.sql

{{
  config(
    materialized = 'table',
    unique_key = 'eor_contract_id',
    schema = 'contracts',
    tags = ['hourly']
  )
}}

with redlines as (
    select
        eor_contract_id,
        min(created_at) as first_redline_requested_at
    from {{ ref('int_eor_redline_requests') }}
    group by 1
),

qes as (
    select
        sow.eor_contract_id,
        count(*) as qes_count
    from {{ ref('stg_deel_public__eor_sow_qes') }} as qes
        inner join {{ ref('int_eor_sow') }} as sow
            on qes.eor_sow_id = sow.eor_sow_id
    where sow.is_initial
    group by 1
),

hourly_eor as (
    select distinct tt.internal_contract_id as contract_id
    from {{ ref('int_deel_time_tracking_new') }} as tt
    where tt.is_contract_hourly = true
),

ea_client_review as (
    select distinct f.eor_contract_id
    from {{ ref('stg_deel_public__eor_employee_onboarding_state_logs') }} as l
        left join {{ ref('stg_deel_public__eor_employee_onboarding_flows') }} as f
            on l.onboarding_flow_id = f.onboarding_id
    where l.transition_step in ('EA_SENT_TO_CLIENT', 'EA_APPROVED_BY_CLIENT')
),

amendments_pre_ea as (
    select distinct f.eor_contract_id
    from {{ ref('stg_deel_public__eor_employee_onboarding_state_logs') }} as l
        left join {{ ref('stg_deel_public__eor_employee_onboarding_flows') }} as f
            on l.onboarding_flow_id = f.onboarding_id
    where l.transition_step in ('EA_AMENDMENT_CREATED')

),

mobility_visas as (
    select distinct contracts.contract_id
    from {{ ref('int_mobility_contract_documents') }} as mobility_cases
        inner join {{ ref('int_contracts') }} as contracts
            on mobility_cases.contract_oid = contracts.contract_oid
),

final as (
    select

        -- Primary key
        ec.eor_contract_id,

        -- IDs
        onb.onboarding_id as onboarding_flow_id,

        -- Numerics
        onb.onboarding_duration_days,
        qes.qes_count,
        ntile(10) over (order by onb.onboarding_duration_days) as onboarding_duration_percentile_group,

        -- Booleans
        coalesce(ec.is_ea_wet_ink_signature_required, false) as is_ea_wet_ink_signature_required,
        rl.eor_contract_id is not null as has_redline,
        qes.eor_contract_id is not null as has_qes,
        he.contract_id is not null as is_hourly,
        v.contract_id is not null as has_mobility_visa,
        ecr.eor_contract_id is not null as has_ea_client_review,
        ape.eor_contract_id is not null as has_amendment_pre_ea,
        iff(
            coalesce(ec.is_ea_wet_ink_signature_required, false) = false
            and has_redline = false
            and has_qes = false
            and is_hourly = false
            and has_mobility_visa = false
            and has_ea_client_review = false
            and has_amendment_pre_ea = false, true, false
        ) as has_no_obstacles,

        -- Timestamps
        rl.first_redline_requested_at

    from {{ ref('int_eor_contracts') }} as ec
        inner join {{ ref('base_eor_employee_onboarding_flows') }} as onb
            on ec.eor_contract_id = onb.eor_contract_id
        left join redlines as rl
            on ec.eor_contract_id = rl.eor_contract_id
        left join qes
            on ec.eor_contract_id = qes.eor_contract_id
        left join hourly_eor as he
            on ec.contract_id = he.contract_id
        left join mobility_visas as v
            on ec.contract_id = v.contract_id
        left join ea_client_review as ecr
            on ec.eor_contract_id = ecr.eor_contract_id
        left join amendments_pre_ea as ape
            on ec.eor_contract_id = ape.eor_contract_id
    where onb.is_ea_countersigned
)

select * from final
