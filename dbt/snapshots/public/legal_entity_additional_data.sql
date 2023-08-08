{% snapshot legal_entity_additional_data_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'legal_entity_additional_data_id',
    strategy = 'check',
    check_cols = 'all',
    enabled = false
  )
}}

-- snapshot is disabled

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
from
    {{ source('deel_public', 'legalentityadditionaldata') }}

{% endsnapshot %}

