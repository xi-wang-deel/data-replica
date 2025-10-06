-- int_gp_customer_deliverables.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    schema = 'payroll',
    tags = ['hourly']
  )
}}

with customer_deliverables as ( -- facts for customer deliverables
    select *
    from {{ ref('stg_deel_public__customer_deliverables') }}
),

-- list of deliverables per entity
customer_deliverable_entities as (
    select *
    from {{ ref('stg_deel_public__customer_deliverable_legal_entities') }}
),

-- dim query for customer deliverable document type
customer_deliverable_doc_type as (
    select *
    from {{ ref('stg_deel_public__customer_deliverable_document_types') }}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['cd.customer_deliverable_id' , 'cde.legal_entity_id']) }} as unique_key,
        cd.customer_deliverable_id,
        cd.document_type_id,
        cde.legal_entity_id,

        -- Strings
        cd.country_code,
        cd.region_code,
        cd.name as document_name,
        cd.name_locale as document_name_local,
        cdd.label as document_type_label,
        cd.description as document_description,
        cdd.description as document_type_description,
        cd.cadence,
        cd.delivery_method,
        cd.document_status,

        -- Numerics
        cd.days_after_approval,

        -- Booleans
        -- Dates
        cd.created_at as customer_deliverable_created_at,
        cde.created_at as entity_document_created_at,
        cd.updated_at as customer_deliverable_updated_at,
        cde.updated_at as entity_document_updated_at


    from customer_deliverables as cd
        left join customer_deliverable_entities as cde
            on cd.customer_deliverable_id = cde.deliverable_id
        left join customer_deliverable_doc_type as cdd
            on cd.document_type_id = cdd.customer_deliverable_document_type_id
)

select *
from final
