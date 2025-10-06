-- stg_deel_public__country_employer_checks.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly']
  )
}}

with final as (
    select
        id as check_id,
        country,
        description,
        title,
        stage,
        category,
        otherdescription as other_description,
        workvisaapplies as work_visa_applies,
        docsrequired as are_docs_required,
        active as is_active,
        createdat as created_at,
        deletedat as deleted_at,
        updatedat as updated_at,
        _fivetran_deleted,
        _fivetran_synced
    from {{ source('deel_public', 'countryemployerchecks') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
