-- stg_deel_it_public__audit_logs

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        id,
        created_at,
        stored_data,
        table_name,
        stored_data['Model']['ID']::varchar as model_id,
        stored_data['Sku']::varchar as sku,
        stored_data['ProductID']::varchar as product_id,
        stored_data['InternalInOrganizationID']::varchar as internal_in_organization_id,
        stored_data['Availability']::variant as availability,
        stored_data['IsActive']::boolean as is_active,
        stored_data['ModelV2']['ID']::varchar as modelv2_id,
        stored_data['AuditableModel']['ID']::varchar as auditable_model_id,
        stored_data['Status']::varchar as status,
        stored_data['Grade']::varchar as grade
    from {{ source('deelit_public_stream', 'audit_logs') }}
    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'
)

select * from final
