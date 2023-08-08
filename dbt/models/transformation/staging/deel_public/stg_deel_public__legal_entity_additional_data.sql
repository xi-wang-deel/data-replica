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
        createdat as created_at,
        updatedat as updated_at,
        deletedat as deleted_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'legalentityadditionaldata') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
