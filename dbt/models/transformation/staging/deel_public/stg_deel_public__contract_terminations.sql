-- stg_deel_public__contract_terminations

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as contract_termination_id,
        termination_reason_id,
        initiated_by_profile_id,
        contract_id,
        termination_letter_id,
        termination_impact_id,
        custom_termination_reason_id,
        amended_contract_termination_id,

        -- Strings
        initiated_by_side,
        null as description,
        eligible_for_rehire_reason,
        eligible_for_rehire_type as eligible_for_rehire_raw,
        application_type,
        payment_strategy,
        version_status,
        prolongation_type,

        -- Numerics

        -- Booleans
        coalesce(eligible_for_rehire_type = 'YES', false) as is_eligible_for_rehire,

        -- Dates
        completion_date::timestamp_tz as completion_date,
        completion_plain_date,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_public_stream', 'contract_terminations') }}
    where
        "_meta/op" != 'd'
        and id not in (390515, 511425) --TODO: this should be fixed by talking to engineering to see which record is correct
)

select *
from final
