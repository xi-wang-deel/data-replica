-- stg_deel_public__etl_data_rows.sql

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
        id as etl_data_row_id,
        job_id,

        -- Timestamps
        created_at,
        updated_at,

        -- Semi-structured data
        data,
        errors,
        warnings

    from {{ source('deel_public', 'etl_data_rows') }}
    where
        _fivetran_deleted = false
)

select *
from final
