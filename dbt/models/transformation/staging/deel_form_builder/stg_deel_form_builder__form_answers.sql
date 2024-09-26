-- stg_deel_form_builder__form_answers.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_form_builder',
    unique_key = 'form_answer_id',
    tags = ['hourly']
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
        selected_option_ids,
        selected_option_strings,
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
        start_date,
        end_date,

        -- Timestamps

        created_at,
        updated_at,
        _fivetran_synced
        -- Semi-structured data

    from {{ source('deel_form_builder', 'form_answers') }}
    where
        _fivetran_deleted = false
)

select *
from final
