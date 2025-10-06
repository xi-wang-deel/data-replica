-- int_mobility_case_dates

{{
  config(
    materialized = 'view',
    schema = 'mobility',
    unique_key = 'case_date_id',
    tags = ['hourly', 'mobility']
  )
}}

with final as (
    select
        id as case_date_id,
        case_id,
        organization_id,
        name as case_date_name,
        details as case_date_details,
        created_at as case_date_created_at,
        updated_at as case_date_updated_at,
        deleted_at as case_date_deleted_at,
        due_date as case_date_due_date
    from {{ ref('stg_deel_mobility__case_dates') }}
)

select * from final
