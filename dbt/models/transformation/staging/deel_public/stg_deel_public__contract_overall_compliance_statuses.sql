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
        created_at::timestamp_tz as compliance_status_created_at,
        updated_at::timestamp_tz as compliance_status_updated_at,
        flow_published_at::timestamp_tz as fivetran_synced_at

    from {{ source('deel_public_stream', 'contract_overall_compliance_statuses') }}
    where
        "_meta/op" != 'd'
        and deleted_at is null
)

select *
from final
