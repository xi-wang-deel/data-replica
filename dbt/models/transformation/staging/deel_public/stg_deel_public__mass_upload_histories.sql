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
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_public_stream', 'mass_upload_histories') }}
    where
        "_meta/op" != 'd'
)

select *
from final
