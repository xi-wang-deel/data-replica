--stg_deel_mobility__visa_quotes.sql

{{ config(
    materialized = 'view',
    schema = 'deel_mobility',
    tags = ['hourly']
) }}


with final as (
    select
        --ids
        id,
        assessment_id,
        applicant_id,
        invoice_id,
        visa_type_id,

        --strings
        note as quote_rejection_reason,
        status as quote_status,
        estimated_date as estimated_weeks_to_completion,
        applicant_cost['currency']::string as applicant_cost_currency,
        dependent_cost['currency']::string as dependent_cost_currency,

        --numerics
        dependents as dependents_quantity,
        applicant_cost['amount']::integer as applicant_cost_amount,
        dependent_cost['amount']::integer as dependent_cost_amount,

        --dates
        acceptance_date,

        --timestamps
        created_at,
        updated_at,
        processed_at as invoice_processed_at,

        --semi-structured
        applicant_cost,
        dependent_cost

    from {{ source('deel_mobility', 'visa_quotes') }}
    where _fivetran_deleted = false
)

select *
from final
