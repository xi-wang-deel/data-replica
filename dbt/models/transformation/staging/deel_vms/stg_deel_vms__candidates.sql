-- stg_deel_vms__candidates.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_vms',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- IDs
        id as candidate_id,
        public_id,
        talent_id,
        vendor_requisition_id,
        approval_request_id,
        contract_id,
        created_by as created_by_id,
        updated_by as updated_by_id,

        -- Strings
        first_name,
        last_name,
        email,
        job_title,
        status as candidate_status,
        residence_country,
        open_to_work_countries,
        right_to_work_countries,
        avatar_url,
        linkedin_url,
        portfolio_url,
        note,
        currency,
        rate_scale,

        -- Numerics
        rate,
        yoe,

        -- Timestamps
        rejected_at,
        approved_at,
        status_updated_at,
        created_at,
        updated_at

    from
        {{ source('deel_vms_stream', 'candidates') }}
    where
        "_meta/op" != 'd'
        and candidate_id != '25766'
)

select *
from final
