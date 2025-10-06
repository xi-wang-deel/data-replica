-- int_deel_engine_rule_categories.sql

{{
  config(
    materialized = 'table',
    unique_key = 'rule_category_id',
    schema = 'mobility',
    tags = ['hourly']
  )
}}

/*
    A single rule can have one or more categories, and each category can have several dimensions (e.g. bopt, document, etc.).
    The category dimension and the category itself have the same data source and are linked by the parent ID
*/

with rule_output_bopt as (
    select * from {{ ref('stg_deel_engine__rule_outputs') }}
    where definition_id = '6be36b19-80a8-4f81-90e5-4ebef9d05242'
),

rule_output_is_document_required as (
    select * from {{ ref('stg_deel_engine__rule_outputs') }}
    where definition_id = '844776ed-e713-4a1a-95a2-48e236508a93'
),

final as (
    select
        -- IDs
        category.rule_output_id as rule_category_id,
        category.rule_id,

        -- Strings
        category.rule_output_value as category_name,
        bopt.rule_output_value as bopt_action,
        iff(is_doc_req.rule_output_value = 'true', true, false) as is_document_required,

        -- Numerics

        -- Booleans

        -- Timestamps
        category.created_at as category_created_at,
        category.updated_at as category_updated_at,
        bopt.created_at as bopt_created_at,
        bopt.updated_at as bopt_updated_at,
        is_doc_req.created_at as is_doc_required_created_at,
        is_doc_req.updated_at as is_doc_required_updated_at

    from {{ ref('stg_deel_engine__rule_outputs') }} as category
        inner join rule_output_bopt as bopt
            on category.parent_id = bopt.parent_id
        inner join rule_output_is_document_required as is_doc_req
            on category.parent_id = is_doc_req.parent_id
    where category.definition_id = 'ddafa563-19cf-4cd0-8325-4de362d2b858'
)

select *
from final
