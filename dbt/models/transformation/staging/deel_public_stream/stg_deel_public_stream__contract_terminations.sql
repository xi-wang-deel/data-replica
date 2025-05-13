-- stg_deel_public_stream__contract_terminations

{{
  config(
    materialized = 'view',
    schema = 'deel_public_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as contract_termination_id,

        -- IDs
        termination_impact_id,
        parent_work_statement_id,
        contract_id,
        amended_contract_termination_id,
        initiated_by_profile_id,
        termination_reason_id,
        public_id,
        initiated_by_side,
        termination_letter_id,
        applied_work_statement_id,
        custom_termination_reason_id,
        organization_id,

        -- Strings
        eligible_for_rehire_type,
        "_meta/op" as meta_op,
        attachment_key,
        payment_strategy,
        application_type,
        applied_application_type,
        version_status,
        source_type,
        message_from_initiator,
        action_type,
        prolongation_type,
        termination_reason_description,
        termination_type,
        update_status,
        attachment_filename,
        eligible_for_rehire_reason,

        -- Numerics

        -- Booleans

        -- Dates
        completion_plain_date,
        termination_notice_date,

        -- Timestamps

        -- Semi-structured data

        -- Other
        flow_published_at,
        termination_notice_timestamp,
        updated_at,
        completion_date,
        attachment_updated_at,
        deleted_at,
        created_at

    from {{ source('deel_public_stream', 'contract_terminations_live') }}
    where "_meta/op" != 'd'
)

select *
from final
