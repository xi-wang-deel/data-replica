-- int_deposit_refunds_contract_termination

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    tags = ['hourly']
  )
}}

with contracts as (
    select
        contract_id,
        contract_type,
        contract_type_main,
        status,
        end_date,
        has_termination_details,
        termination_created_at,
        latest_hourly_report_reported_at,
        last_status_updated_at,
        client_signed_at,
        worker_signed_at

    from {{ ref('int_contracts') }}
),

eor_contracts as (
    select
        contract_id,
        contract_type_main,
        contract_type,
        case
            when status = 'completed' then end_date -- When the contract is completed, there is no termination date -> We use end_date
            when (client_signed_at is null or worker_signed_at is null) then coalesce(worker_signed_at, client_signed_at) -- When the contract as not been signed by both parts, the contract never started -> We use one of these as reference point (client_signed_at, worker_signed_at)
            when status in ('cancelled', 'user_cancelled') and has_termination_details = true then termination_created_at -- When the contract is cancelled or user_cancelled, if we have termination info, we use termination info
            when status in ('cancelled', 'user_cancelled') and has_termination_details = false then end_date -- Wen the contract is cancelled or user_cancelled, if we do not have termination info -> We use end date
        end as refund_for_contract_termination_from_date,
        case
            when status = 'completed' then 'eor_completed__end_date' -- When the contract is completed, there is no termination date -> We use end_date
            when (client_signed_at is null or worker_signed_at is null) then 'eor_not_started__coalesce_worker_signed_at_client_signed_at' -- When the contract as not been signed by both parts, the contract never started -> We use one of these as reference point (client_signed_at, worker_signed_at)
            when status in ('cancelled', 'user_cancelled') and has_termination_details = true then 'eor_cancelled_with_termination_details__termination_creation' -- When the contract is cancelled or user_cancelled, if we have termination info, we use termination info
            when status in ('cancelled', 'user_cancelled') and has_termination_details = false then 'eor_cancelled_without_termination_details__end_date' -- When the contract is cancelled or user_cancelled, if we do not have termination info -> We use end date
            else 'eor__no_refund_expected'
        end as refund_for_contract_termination_from_description

    from contracts
    where contract_type_main = 'eor'
),

ic_contracts as (
    select
        contract_id,
        contract_type_main,
        contract_type,
        case
            when end_date is null then latest_hourly_report_reported_at -- If do not have the end_date of the contract -> We use the last hourly report as point of reference
            when end_date is not null then end_date -- If we have the end date -> We use end date
        end as refund_for_contract_termination_from_date,
        case
            when end_date is null then 'ic_withtout_end_date__latest_hourly_report_reported_at' -- If do not have the end_date of the contract -> We use the last hourly report as point of reference
            when end_date is not null then 'ic_with_end_date__end_date' -- If we have the end date -> We use end date
            else 'ic__no_refund_expected'
        end as refund_for_contract_termination_from_description

    from contracts
    where contract_type_main = 'ic'
),

gp_contracts as (
    select
        contract_id,
        contract_type_main,
        contract_type,

        case
            when status = 'onboarding' then client_signed_at
            when has_termination_details = true then termination_created_at -- If we have termination info, we use termination info
            when has_termination_details = false and end_date is not null then end_date -- If we do not have termination info -> We use end date
            when has_termination_details = false and end_date is null and status in ('user_cancelled', 'cancelled') then last_status_updated_at -- If the contract is cancelled and we do not have termination details nor end_date -> We use the last status update as reference point
        end as refund_for_contract_termination_from_date,
        case
            when status = 'onboarding' then 'gp_onboarding__client_signed_at'
            when has_termination_details = true then 'gp_with_termination_details__termination_creation' -- If we have termination info, we use termination info, the contract can still be ongoing with an upcoming termination.
            when has_termination_details = false and end_date is not null then 'gp_without_termination_details__end_date' -- If we do not have termination info -> We use end date
            when
                has_termination_details = false and end_date is null and status in ('user_cancelled', 'cancelled')
                then 'gp_without_termination_details_and_end_date__last_status_updated_at'
            else 'gp__no_refund_expected'
        end as refund_for_contract_termination_from_description

    from contracts
    where contract_type_main = 'gp' or contract_type = 'gp_client_agreement'
),

unioned as (
    select *
    from eor_contracts
    union all
    select *
    from ic_contracts
    union all
    select *
    from gp_contracts
),

final as (
    select

        -- IDs
        contract_id,

        -- Strings
        contract_type_main,
        contract_type,
        refund_for_contract_termination_from_description,

        -- Numerics

        -- Booleans

        -- Dates
        refund_for_contract_termination_from_date::date as refund_for_contract_termination_from_date

        -- Timestamps

        -- Semi-structured data

    from unioned
)

select *
from final
