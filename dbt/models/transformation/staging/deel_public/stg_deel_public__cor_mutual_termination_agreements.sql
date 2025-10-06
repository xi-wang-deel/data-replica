-- stg_deel_public__cor_mutual_termination_agreements.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['daily']
  )
}}

with final as (
    select
        -- IDs
        id as cor_mutual_termination_agreement_id,
        public_id,
        contract_id,
        proposed_termination_id,
        honoring_notice_period_termination_id,
        document_instance_id,
        submitted_by as submitted_by_profile_id,
        worker_profile_id,
        client_profile_id,


        -- Strings
        status,
        document_file_path,
        worker_signature,
        worker_signature_status,
        client_signature,
        client_signature_status,
        additional_comment,

        -- Dates
        proposed_date,
        honoring_notice_period_date,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        applied_at::timestamp_tz as applied_at

    from {{ source('deel_public_stream', 'cor_mutual_termination_agreements') }}
    where "_meta/op" != 'd'
    -- adding qualify to dedup as hotfix
    --https://letsdeel.slack.com/archives/C06BXR86VJ7/p1740177219954589?thread_ts=1740174289.139089&cid=C06BXR86VJ7
    qualify row_number() over (partition by contract_id order by created_at desc) = 1
)

select *
from final
