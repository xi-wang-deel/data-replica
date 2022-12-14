--stg_legalpad_product__customeranswer.sql

{{
  config(
    materialized = 'view',
    schema = 'product_legalpad',
    tags = ['legalpad']
  )
}}

with source as (
    select
        -- ids
        id as answer_id,
        case_id as case_id,
        form_id as form_id,
        user_id as user_id,
        parent_id as parent_id,
        question_id as question_id,
        section_id as section_id,

        -- strings
        case
            when section_id = 1
                then 'Personal Information'
            when section_id = 2
                then 'Extraordinary Ability'
            when section_id = 3
                then 'Employment Information'
            when section_id = 4
                then 'Company Information'
        end as section_name,
        group_name as group_name,
        field_name as field_name,
        field_type as field_type,
        field_value as field_value,
        iteration_key as iteration_key,
        field_placeholder as field_placeholder,

        -- boolean
        is_required as is_required,
        case
            when field_value is null
                then 1
            else 0
        end as is_empty_field_value,

        -- dates
        created_at as created_at,
        deleted_at as deleted_at,
        updated_at as updated_at,
        _fivetran_synced
    from {{ source('app2', 'questionnaire_customeranswer') }}
    where
        _fivetran_deleted != true and question_id not in ('25', '6', '7', '10')
    -- excluding these questions and answers per product team request
    )

select *
from source
