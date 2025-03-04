-- stg_deel_public__my_sales_snowflake_audits.sql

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
        id as my_sales_snowflake_audit_id,
        record_id as uid,
        requested_by as requested_by_admin_user_id,
        approved_by as approved_by_admin_user_id,

        -- Strings
        topic,
        adjustment_type,

        -- Timestamps
        request_created_at,
        request_approved_at,
        created_at,
        updated_at,

        -- Semi-structured data
        meta_data,
        parse_json(meta_data) as parsed_meta_data

    from {{ source('deel_public', 'my_sales_snowflake_audits') }}
    where
        _fivetran_deleted = false
        and record_id is not null
)

select *
from final
