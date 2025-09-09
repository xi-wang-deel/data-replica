-- stg_deel_it_public__collection_requests

{{
  config(
    materialized = 'view',
    schema = 'deel_it_public',
    tags = ['bi_daily']
  )
}}

with final as (

    select
        -- ids
        id,
        shipment_id,
        user_confirmed_address_id,
        created_by,
        updated_by,

        -- strings
        status,
        form_link,
        additional_notes,
        shipment_labels_status,
        user_availability,
        form_sent_at_times,

        -- numerics
        number_of_parcels_to_collect,
        array_size(parse_json(user_availability)) as user_availability_count,
        array_size(parse_json(form_sent_at_times)) as form_sent_count,

        -- booleans
        can_use_drop_point,

        -- dates
        parse_json(user_availability)[0]::date as user_availability_1,
        parse_json(user_availability)[1]::date as user_availability_2,
        parse_json(user_availability)[2]::date as user_availability_3,
        parse_json(user_availability)[3]::date as user_availability_4,

        -- timestamps
        created_at,
        updated_at,
        parse_json(form_sent_at_times)[0]::datetime as form_first_sent_at,
        parse_json(form_sent_at_times)[array_size(parse_json(form_sent_at_times)) - 1]::datetime as form_last_sent_at,
        form_last_opened_by_user_at

    from {{ source('deelit_public_stream', 'collection_requests') }}

    -- Estuary ingestion column to remove soft deletes
    where "_meta/op" != 'd'

)

select * from final
