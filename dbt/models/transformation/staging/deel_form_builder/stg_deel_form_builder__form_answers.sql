-- stg_deel_form_builder__form_answers.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_form_builder',
    unique_key = 'form_answer_id',
    tags = ['hourly','test-tag']
  )
}}

with final as (
    select
        -- IDs
        id as form_answer_id,
        form_submission_id,
        form_element_id,


        -- Strings
        type as answer_type,
        answer,
        parse_json(selected_option_ids) as selected_option_ids,
        parse_json(selected_option_strings) as selected_option_strings,
        paragraph,
        value,
        address_country,
        address_city,
        address_state,
        address_street,
        address_number,
        address_zip_code,
        phone_number,
        email,

        -- Numerics

        -- Booleans

        -- Dates
        start_date::timestamp_tz as start_date,
        end_date::timestamp_tz as end_date,

        -- Timestamps

        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,
        flow_published_at::timestamp_tz as _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_form_builder_stream', 'form_answers') }}
    where
        "_meta/op" != 'd'
)

select *
from final
