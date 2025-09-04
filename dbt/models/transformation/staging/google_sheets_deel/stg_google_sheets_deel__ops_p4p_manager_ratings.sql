-- stg_google_sheets_deel__ops_p4p_manager_ratings.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with manager_ratings as (
    select * from {{ source('google_sheets_inhouse_ingestion', 'ops_p4p_manager_ratings') }}
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['email_address', 'timestamp']) }} as id,
        -- Strings
        email_address as submitter_email,
        employee_email as employee_email,
        comment as comment,
        team as team,
        -- Timestamps
        timestamp as submitted_at,
        -- Numbers
        try_cast(score as float) as manager_rating,
        -- Dates
        to_date(month, 'YYYY - MM') as rating_month
    from manager_ratings
)

select * from final
