-- dim_vendor_requisitions.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'extras',
    tags = ['daily'],
) }}

with final as (
    select
        -- IDs
        vendor_requisition_id,
        public_id,
        organization_vendor_id,
        vendor_id,
        requisition_id,
        created_by_id,
        updated_by_id,

        -- Strings
        fee_title,
        fee_description,

        -- Timestamps
        created_at,
        updated_at

    from {{ ref('stg_deel_vms__vendor_requisitions') }}
)

select *
from final
