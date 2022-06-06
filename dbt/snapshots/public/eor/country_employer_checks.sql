{% snapshot country_employer_checks_snapshot %}

{{ config(
    tags = ['hourly', 'deel_snapshot', 'snapshot'],
    target_schema = 'deel_public',
    unique_key = 'check_id',
    strategy = 'check',
    check_cols = 'all',
  )
}}

select 
    id as check_id,
    country,
    docsrequired as are_docs_required,
    description,
    active as is_active,
    title,
    workvisaapplies as work_visa_applies,
    createdat as created_at,
    deletedat as deleted_at,
    stage,
    category,
    otherdescription as other_description,
    updatedat as updated_at,
    _fivetran_deleted,
    _fivetran_synced
from
    {{ source('deel_public', 'countryemployerchecks') }}

{% endsnapshot %}