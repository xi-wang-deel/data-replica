--int_all_contracts_activation_dates.sql

{{ config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
) }}


with all_contracts as (
    select *
    from {{ ref('stg_deel_public__contract') }}
),

ic_activation_deactivation as (
    select
        contract_oid,
        contract_type,
        greatest(client_signed_at, contractor_signed_at) as activated_at, -- latest date when both signatures are completed
        completed_at as deactivated_at,
        iff(completed_at is null and client_signed_at is not null and contractor_signed_at is not null, true, false) as is_active_now
    from all_contracts
    where
        contract_type in ('ongoing_time_based', 'pay_as_you_go_time_based', 'payg_tasks', 'payg_milestones')
        -- the above contracts can be shielded or not-shielded, we are not making that separation at this point
),

eor_activation_deactivation as (
    select
        c.contract_oid,
        c.contract_type,
        --for partners we do not track countersignature of an EOR so there is no reliable activation_date
        iff(eors.is_affiliate = true or eors.is_deel = true, bec.deel_countersign_ea_at, null) as activated_at, -- this is always the latest date for countersigning of eor contracts
        to_timestamp_ntz(case when c.completion_date <= current_timestamp() and (eors.is_affiliate = true or eors.is_deel = true) then c.completion_date end) as deactivated_at,
        iff(c.status = 'in_progress', true, false) as is_active_now
    from {{ ref('base_eor_contracts') }} bec
        left join all_contracts c
            on c.contract_id = bec.contract_id
        left join {{ ref('stg_deel_public_eor__eors') }} eors
            on eors.eor_id = bec.eor_id
    where
        c.contract_type = 'eor'
),

hris_activation_deactivation as (
    select
        contract_oid,
        contract_type,
        created_at as activated_at, -- activation date when contract is loaded to the HR platform
        to_timestamp_ntz(case when completed_at <= current_timestamp() then completed_at end) as deactivated_at,
        iff((completed_at is null or completed_at > current_timestamp()) and created_at is not null, true, false) as is_active_now
    from all_contracts
    where
        contract_type = 'hris_direct_employee'
),

gp_activation_deactivation as (
    select
        c.contract_oid,
        c.contract_type,
        to_timestamp_ntz(gp.first_cycle_generated_start_date) as activated_at, -- activation date based on deel starts doing payroll
        to_timestamp_ntz(last_day(gp.last_cycle_generated_start_date)) as deactivated_at, -- deactivation date based on deel stops doing payroll
        iff(current_timestamp() between gp.first_cycle_generated_start_date and last_day(gp.last_cycle_generated_start_date), true, false) as is_active_now
    from {{ ref('int_gp_employments_enriched') }} gp
        left join all_contracts c
            on c.contract_oid = gp.contract_oid
    where
        c.contract_type = 'global_payroll'
),

final as (
    select *
    from ic_activation_deactivation
    union all
    select *
    from eor_activation_deactivation
    union all
    select *
    from hris_activation_deactivation
    union all
    select *
    from gp_activation_deactivation

)

select *
from final
