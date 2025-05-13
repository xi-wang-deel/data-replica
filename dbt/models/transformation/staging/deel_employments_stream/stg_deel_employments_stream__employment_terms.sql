-- stg_deel_employments_stream__employment_terms

{{
  config(
    materialized = 'view',
    schema = 'deel_employments_stream',
    tags = ['ddd_source', 'estuary_staging']
  )
}}

with final as (
    select
        -- Primary Key
        id as employment_term_id,

        -- IDs
        work_location_id,
        employment_id,

        -- Strings
        scale,
        location,
        last_payroll_reference,
        overtime_status,
        comments,
        division,
        department,
        change_type,
        "_meta/op" as meta_op,
        type,
        pay_type,
        overtime_rate,
        change_reason,
        status,
        custom_change_reason,
        job_title,
        first_payroll_reference,
        scope,
        pay_currency,

        -- Numerics
        full_time_percentage,
        product_area,
        rate,
        estimated_employer_cost,

        -- Booleans

        -- Dates
        start_date,
        effective_date,
        end_date,
        salary_backdated_from,
        desired_start_date,

        -- Timestamps

        -- Semi-structured data
        amended_items,

        -- Other
        flow_published_at,
        updated_at,
        created_at

    from {{ source('deel_employment_stream', 'employment_terms_live') }}
    where "_meta/op" != 'd'
)

select *
from final
