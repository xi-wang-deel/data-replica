-- int_eor_incorrect_quote_validation_reports.sql

{{ config(
    materialized = 'view',
    schema = 'contracts',
    tags = ['hourly', 'eor']
) }}

with final as (

    select

        reports.*,
        min_by(eor_contracts.eor_contract_id, contracts.created_at) as eor_contract_id_first_created_after_report,
        min_by(contracts.contract_id, contracts.created_at) as contract_id_first_created_after_report,
        min_by(contracts.contract_oid, contracts.created_at) as contract_oid_first_created_after_report,
        min(contracts.created_at) as contract_first_created_after_report_at,
        datediff(minute, reports.created_at, min(contracts.created_at)) as time_from_report_to_first_contract_creation_minutes,
        time_from_report_to_first_contract_creation_minutes <= 60 as was_contract_creation_completed

    from
        {{ ref('stg_deel_public__eor_incorrect_quote_validation_reports') }} as reports
        left join {{ ref('stg_deel_public__profile') }} as profiles
            on reports.reporter_user_id = profiles.user_id
        left join {{ ref('stg_deel_public__contract') }} as contracts
            on profiles.profile_id = contracts.creator_profile_id
        left join {{ ref('stg_deel_public__eor_contracts') }} as eor_contracts
            on contracts.contract_id = eor_contracts.contract_id
    where contracts.created_at > reports.created_at
    group by all


)

select

    -- IDs
    quote_validation_report_id,
    reporter_user_id,
    eor_contract_id_first_created_after_report,
    contract_id_first_created_after_report,
    contract_oid_first_created_after_report,

    -- Strings
    job_scope,
    job_title,
    additional_info,

    -- Numerics
    time_from_report_to_first_contract_creation_minutes,

    -- Booleans
    incorrect_job_title_result,
    incorrect_job_scope_result,
    was_contract_creation_completed,

    -- Timestamps
    created_at,
    updated_at,
    contract_first_created_after_report_at

from final
