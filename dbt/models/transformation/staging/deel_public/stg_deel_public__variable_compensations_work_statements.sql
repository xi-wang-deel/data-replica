-- stg_deel_public__variable_compensations_work_statements.sql

{{
  config(
    materialized = 'view',
    schema = 'deel_public',
    unique_key = 'variable_compensation_work_statement_id',
    tags = ['hourly']
  )
}}

with final as (
    select

        -- IDs
        id as variable_compensation_work_statement_id,
        work_statement_id
        variable_compensation_id,


        -- Strings

        -- Numerics

        -- Booleans
        _fivetran_deleted,

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data


    from {{ source('deel_public', 'variable_compensations_work_statements') }}
)

select *
from final
