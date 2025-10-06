-- stg_employees__pmc_calibration_scores

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_PEOPLE_ANALYTICS_DB'),
    schema = 'employees',
    tags = ['people']
  )
}}

with final as (
    select
        -- Primary Key

        -- IDs
        worker_id::number as worker_id,

        -- Strings
        cycle,


        -- Numerics
        _row,
        calibrated_score::float as calibrated_score,
        -- Booleans

        -- Dates

        -- Timestamps
        inserted_at

        -- Semi-structured data

        -- Other

    from {{ source('google_sheets_inhouse_ingestion', 'pmc_calibration_scores') }}

)

select *
from final
qualify row_number() over (partition by worker_id, cycle, calibrated_score order by calibrated_score desc) = 1
