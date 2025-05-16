-- dim_comments.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'extras',
    tags = ['hourly'],
) }}

with final as (
    select
        -- IDs
        comment_id,
        candidate_id,
        public_id,
        org_vendor_id,
        vendor_requisition_id,
        created_by_id,
        updated_by_id,

        -- Strings
        sender_type,
        type,
        comment,

        -- Timestamps
        created_at,
        updated_at
    from {{ ref('stg_deel_vms__comments') }}
)

select *
from final
