-- dim_taxes.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'tax_id',
    schema = 'payroll',
    tags = ['daily']
) }}

with final as (
    select
        -- IDs
        t.tax_id,
        t.entity_rate_field_id,
        t.agency_id,
        t.tax_agency_id_field_id,
        t.jurisdiction_id,

        -- strings
        t.tax_code,
        t.tax_type,
        t.tax_name,
        tra.agency_name,
        tra.display_name,
        tra.registration_name,

        -- numerics

        -- booleans

        -- dates

        -- timestamps
        t.created_at,
        t.updated_at

    from {{ ref('stg_deel_tax_store__taxes') }} as t
        left join {{ ref('stg_deel_tax_store__tax_registration_agencies') }} as tra
            on t.agency_id = tra.agency_id
)

select *
from final
