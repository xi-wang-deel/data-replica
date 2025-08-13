-- stg_deel_it_public__audit_logs

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public'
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
        stored_data['IsActive']::boolean as is_active

    from {{ source('deelit_public_stream', 'audit_logs') }}

)

select * from final
