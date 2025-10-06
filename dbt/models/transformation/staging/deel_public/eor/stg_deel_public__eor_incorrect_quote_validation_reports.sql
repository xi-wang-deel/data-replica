-- stg_deel_public__eor_incorrect_quote_validation_reports.sql


{{ config(
    materialized = 'view',
    schema = 'deel_public',
    tags = ['hourly', 'eor']
) }}

with final as (
    select

        -- IDs
        id as quote_validation_report_id,
        reporter_user_id,

        -- Strings
        job_scope,
        job_title,
        additional_info,

        -- Booleans
        incorrect_job_title_result,
        incorrect_job_scope_result,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

    from {{ source('deel_public_stream','eor_incorrect_quote_validation_reports') }}
    where "_meta/op" != 'd'
)

select *
from final
