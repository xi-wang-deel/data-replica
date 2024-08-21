-- dim_requisitions.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_extra',
    tags = ['daily'],
) }}

with final as (
    select
        -- IDs
        requisition_id,
        public_id,
        organization_id,
        approval_policy_id,
        created_by_id,
        updated_by_id,

        -- Strings
        title,
        requisition_status,
        contract_length_type,
        employment_type,
        currency,
        rate_scale,
        work_mode,
        job_description,
        contract_type,
        close_reason,
        close_note,
        locations,

        -- Numerics
        quantity,
        yoe_min,
        hours_per_month,
        rate_max,
        rate_min,

        -- Timestamps
        start_date,
        end_date,
        status_updated_at,
        iff(requisition_status = 'CLOSED', status_updated_at, null) as closed_at,
        created_at,
        updated_at
    from {{ ref('stg_deel_vms__requisitions') }}

)

select *
from final
