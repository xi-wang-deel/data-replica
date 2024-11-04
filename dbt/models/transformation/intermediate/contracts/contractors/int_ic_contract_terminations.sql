-- int_ic_contract_terminations.sql

{{
  config(
    materialized = 'table',
    unique_key = 'contract_termination_id',
    schema = 'contracts',
    tags = ['hourly']
  )
}}

with contract_terminations as (
    select *
    from {{ ref('stg_deel_public__contract_terminations') }}
),

termination_reasons as (
    select *
    from {{ ref('stg_deel_public__termination_reasons') }}
),

contracts as (
    select *
    from {{ ref('stg_deel_public__contract') }}
),

teams as (
    select *
    from {{ ref('base_team') }}
),

letters as (
    select *
    from {{ ref('stg_deel_public__termination_letters') }}
),

final as (
    select
        -- IDs
        contract_terminations.contract_termination_id,
        termination_reasons.termination_reason_id,
        teams.organization_id,
        contract_terminations.initiated_by_profile_id,
        contract_terminations.contract_id,
        contract_terminations.termination_letter_id,
        letters.file_id as termination_letter_file_id,
        contract_terminations.termination_impact_id,
        contract_terminations.custom_termination_reason_id,

        -- Strings
        contracts.contract_type,
        contracts.contract_type_group,
        termination_reasons.termination_reason,
        termination_reasons.termination_type,
        termination_reasons.frequency,
        contract_terminations.initiated_by_side,
        contract_terminations.description,
        letters.signature_requirement_type,
        letters.cancel_signature_reason,


        -- Numerics

        -- Booleans
        coalesce(termination_reasons.is_addressable, false) as is_addressable, -- coalesce so terms with no reason are not addressable
        case
            when letters.signature_requirement_type in ('NOT_REQUIRED', 'LETTER_ALREADY_SIGNED') then true
            else
                coalesce(letters.client_signed_at is not null and letters.worker_signed_at is not null, false)
        end as is_termination_letter_signed,
        contract_terminations.is_eligible_for_rehire,

        -- Dates
        contract_terminations.completion_date,

        -- Timestamps
        contract_terminations.created_at,
        contract_terminations.updated_at,
        letters.created_at as termination_letter_created_at,
        letters.client_signed_at as termination_letter_client_signed_at,
        letters.worker_signed_at as termination_letter_worker_signed_at,
        greatest(letters.client_signed_at, letters.worker_signed_at) as termination_letter_signed_at

        -- Semi-structured data

    from
        contract_terminations
        left join termination_reasons
            on contract_terminations.termination_reason_id = termination_reasons.termination_reason_id
        left join contracts
            on contract_terminations.contract_id = contracts.contract_id
        left join teams
            on contracts.team_id = teams.team_id
        left join letters
            on contract_terminations.termination_letter_id = letters.termination_letter_id
)

select *
from final
