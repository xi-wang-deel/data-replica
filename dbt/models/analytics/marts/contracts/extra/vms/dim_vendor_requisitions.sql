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
        work_order_vendor_signed_by_profile_id,
        work_order_hirer_signed_by_profile_id,
        status_updated_by_profile_id,

        -- Strings
        status,
        fee_title,
        fee_description,
        work_order_status,
        work_order_hirer_signer_ip,
        work_order_vendor_signer_ip,
        work_order_vendor_signature,
        work_order_hirer_signature,
        vendor_source,

        -- Timestamps
        work_order_status_updated_at,
        work_order_created_at,
        work_order_vendor_signed_at,
        work_order_hirer_signed_at,
        status_updated_at,
        created_at,
        updated_at

    from {{ ref('stg_deel_vms__vendor_requisitions') }}
)

select *
from final
