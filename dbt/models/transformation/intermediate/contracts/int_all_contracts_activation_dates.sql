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
        contract_id,
        contract_type_group,
        contract_type_main,
        greatest(client_signed_at, contractor_signed_at) as activated_at, -- latest date when both signatures are completed
        completed_at as deactivated_at,
        iff(completed_at is null and client_signed_at is not null and contractor_signed_at is not null, true, false) as is_active_now
    from all_contracts
    where
        contract_type_main = 'ic'
        -- the above contracts can be shielded or not-shielded, we are not making that separation at this point
),


-- note that this model doesn't exclude the internal deel eors. To exclude them, use is_internal = false in fact_contracts
eor_activation_deactivation as (
    select
        c.contract_oid,
        c.contract_id,
        c.contract_type_group,
        c.contract_type_main,
        -- for partner eors take actual_start_date and for the rest take the countersignature date
        case
            when
                eors.is_affiliate = false
                and eors.is_deel = false
                and (bec.actual_start_date < coalesce(c.completion_date, c.completed_at) or coalesce(c.completion_date, c.completed_at) is null)
                and c.client_signed_at is not null
                and c.contractor_signed_at is not null
                then to_timestamp_ntz(bec.actual_start_date)
            when eors.is_affiliate = true or eors.is_deel = true
                then bec.deel_countersign_ea_at
        end as activated_at,
        -- for partner eors take completion_date or completed_at and for the rest take the completion_date
        case
            when
                eors.is_affiliate = false
                and eors.is_deel = false
                and (bec.actual_start_date < coalesce(c.completion_date, c.completed_at) or coalesce(c.completion_date, c.completed_at) is null)
                and c.client_signed_at is not null
                and c.contractor_signed_at is not null
                and coalesce(c.completion_date, c.completed_at) <= current_timestamp()
                then coalesce(c.completion_date, c.completed_at)
            when
                c.completion_date <= current_timestamp()
                and (eors.is_affiliate = true or eors.is_deel = true)
                then c.completion_date
        end as deactivated_at,
        iff(c.status = 'in_progress', true, false) as is_active_now
    from {{ ref('base_eor_contracts') }} as bec
        left join all_contracts as c
            on bec.contract_id = c.contract_id
        left join {{ ref('stg_deel_public_eor__eors') }} as eors
            on bec.eor_id = eors.eor_id
    where
        c.contract_type_main = 'eor'
),

hris_activation_deactivation as (
    select
        contract_oid,
        contract_id,
        contract_type_group,
        contract_type_main,
        created_at as activated_at, -- activation date when contract is loaded to the HR platform
        to_timestamp_ntz(case when completed_at <= current_timestamp() then completed_at end) as deactivated_at,
        iff((completed_at is null or completed_at > current_timestamp()) and created_at is not null, true, false) as is_active_now
    from all_contracts
    where
        contract_type_main = 'hris'
),

cmod_activation_deactivation as (
    select
        contract_oid,
        contract_id,
        contract_type_group,
        contract_type_main,
        created_at as activated_at, -- activation date when contract is loaded to the HR platform
        to_timestamp_ntz(case when completed_at <= current_timestamp() then completed_at end) as deactivated_at,
        iff((completed_at is null or completed_at > current_timestamp()) and created_at is not null, true, false) as is_active_now
    from all_contracts
    where
        contract_type_main = 'cmod'
),

gp_activation_deactivation as (
    select
        c.contract_oid,
        c.contract_id,
        c.contract_type_group,
        c.contract_type_main,
        to_timestamp_ntz(gp.first_cycle_start_date_no_offcycle) as activated_at, -- activation date based on deel starts doing payroll
        to_timestamp_ntz(gp.last_payroll_end_date_no_offcycle) as deactivated_at, -- deactivation date based on deel stops doing payroll
        iff(current_timestamp() between gp.first_cycle_start_date_no_offcycle and gp.last_payroll_end_date_no_offcycle, true, false) as is_active_now
    from {{ ref('int_deel_employment_enriched') }} as gp
        left join all_contracts as c
            on gp.contract_oid = c.contract_oid
    where
        c.contract_type_main = 'gp'
),

peo_activation_deactivation as (
    select
        peo.deel_contract_oid as contract_oid,
        c.contract_id,
        c.contract_type_group,
        c.contract_type_main,
        to_timestamp_ntz(peo.activated_at) as activated_at,
        to_timestamp_ntz(peo.deactivated_at) as deactivated_at,
        iff(peo.deactivated_at is null and peo.activated_at < current_timestamp, true, false) as is_active_now
    from {{ ref('stg_deel_peo__peo_contracts') }} as peo
        left join all_contracts as c
            on peo.deel_contract_oid = c.contract_oid
    where
        c.contract_type_main = 'peo'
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
    from cmod_activation_deactivation
    union all
    select *
    from gp_activation_deactivation
    union all
    select *
    from peo_activation_deactivation
)

select *
from final
