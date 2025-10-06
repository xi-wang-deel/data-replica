-- stg_deel_public__eor_contract_job_scope_update_overview.sql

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
        id as job_scope_update_id,
        oid as job_scope_update_oid,
        eor_contract_id,

        -- Strings
        old_job_title,
        new_job_title,
        old_job_description,
        new_job_description,
        reason_for_edit,
        edit_description,

        -- Booleans
        is_auto_quote_validation_passed,

        -- Timestamps
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_public_stream', 'eor_contract_job_scope_update_overview') }}
    where "_meta/op" != 'd'
)

select *
from final
