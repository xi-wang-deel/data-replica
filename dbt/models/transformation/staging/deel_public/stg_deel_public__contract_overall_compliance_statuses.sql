-- stg_deel_public__contract_overall_compliance_statuses.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['bi_daily']
  )
}}

with final as (
    select
        -- IDs
        id as compliance_status_id,
        contract_id,

        -- Strings
        lower(overall_compliance_status) as compliance_status,

        -- Timestamps
        created_at as compliance_status_created_at,
        updated_at as compliance_status_updated_at,
        _fivetran_synced as fivetran_synced_at

    from {{ source('deel_public', 'contract_overall_compliance_statuses') }}
    where
        _fivetran_deleted = false
        and deleted_at is null
)

select *
from final
