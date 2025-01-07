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
    where coalesce(version_status, 'ACTUAL') = 'ACTUAL'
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

contract_extensions as (
    select distinct
        terminations.contract_id,
        terminations.created_at as extended_at,
        previous_termination.completion_plain_date as old_completion_plain_date
    from contract_terminations as terminations
        left join {{ ref('stg_deel_public__contract_terminations') }} as previous_termination
            on terminations.amended_contract_termination_id = previous_termination.contract_termination_id
    where terminations.prolongation_type = 'EXTENSION'
    qualify row_number() over (partition by previous_termination.contract_id order by previous_termination.created_at desc) = 1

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

        -- Booleans
        shield.contract_id is not null as is_shielded,
        coalesce(termination_reasons.is_addressable, false) as is_addressable, -- coalesce so terms with no reason are not addressable
        case
            when letters.signature_requirement_type in ('NOT_REQUIRED', 'LETTER_ALREADY_SIGNED') then true
            else
                coalesce(letters.client_signed_at is not null and letters.worker_signed_at is not null, false)
        end as is_termination_letter_signed,
        contract_terminations.is_eligible_for_rehire,


        -- Dates
        contract_terminations.completion_date,
        contract_terminations.completion_plain_date,
        contract_extensions.old_completion_plain_date,

        -- Timestamps
        contract_terminations.created_at,
        contract_terminations.updated_at,
        letters.created_at as termination_letter_created_at,
        letters.client_signed_at as termination_letter_client_signed_at,
        letters.worker_signed_at as termination_letter_worker_signed_at,
        greatest(letters.client_signed_at, letters.worker_signed_at) as termination_letter_signed_at,
        contract_extensions.extended_at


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
        left join contract_extensions
            on contract_terminations.contract_id = contract_extensions.contract_id
        left join {{ ref('stg_deel_public__shield_contracts') }} as shield
            on contract_terminations.contract_id = shield.contract_id
)

select *
from final
