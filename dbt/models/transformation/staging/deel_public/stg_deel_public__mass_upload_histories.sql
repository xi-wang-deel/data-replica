-- stg_deel_public__mass_upload_histories.sql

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
        id as mass_upload_history_id,
        public_id,
        profile_id,
        async_task_id,
        etl_job_id,

        -- Timestamps
        created_at,
        updated_at

    from {{ source('deel_public', 'mass_upload_histories') }}
    where
        _fivetran_deleted = false
)

select *
from final
