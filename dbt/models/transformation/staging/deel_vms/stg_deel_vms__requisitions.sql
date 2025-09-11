-- stg_deel_vms__requisitions.sql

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
        id as requisition_id,
        public_id,
        organization_id,
        approval_policy_id,
        created_by as created_by_id,
        updated_by as updated_by_id,

        -- Strings
        title,
        status as requisition_status,
        contract_length_type,
        employment_type,
        currency,
        rate_scale,
        work_mode,
        description as job_description,
        service_status,

        -- Added logic to accomodate with the wrong format coming from Fivetran previously
        split(replace(replace(contract_type, '{', ''), '}', ''), ',') as contract_type,

        close_reason,
        close_note,
        -- Added logic to accomodate with the wrong format coming from Fivetran previously
        parse_json(locations::varchar) as locations,

        job_family,
        industry,

        -- Numerics
        quantity,
        yoe_min,
        hours_per_month,
        rate_max,
        rate_min,

        -- Timestamps
        created_at,
        start_date,
        end_date,
        status_updated_at,
        activated_at,
        deactivated_at,
        updated_at

    from
        {{ source('deel_vms_stream', 'requisitions') }}
    where
        "_meta/op" != 'd'
        and organization_id != '34305'
)

select *
from final
