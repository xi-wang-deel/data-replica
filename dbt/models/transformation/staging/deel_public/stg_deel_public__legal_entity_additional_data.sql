-- stg_deel_public__legal_entity_additional_data.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as legal_entity_additional_data_id,
        ispayslipsautomatedmatchingon as is_payslips_automated_matching_on,
        eorworkbookurl as eor_work_book_url,
        payrollworkbookid as payroll_work_book_id,
        legalentityid as legal_entity_id,
        createdat::timestamp_tz as created_at,
        updatedat::timestamp_tz as updated_at,
        deletedat::timestamp_tz as deleted_at,
        "_meta/op" = 'd' as _fivetran_deleted,
        _record_merged_at::timestamp_tz as _fivetran_synced
    from {{ source('deel_public_stream', 'legalentityadditionaldata') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
