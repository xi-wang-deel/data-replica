-- stg_deel_payroll_g2n__comparison_run.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_g2n',
    unique_key = 'comparison_run_id',
    tags = ['hourly']
) }}


with final as (
    select

        -- IDs
        id as comparison_run_id,
        legal_entity_id,
        comparison_id,
        comparison_data_source_one_id,
        comparison_data_source_two_id,
        created_by as created_by_user_id,

        -- Strings
        output:errors[0]::string as errors,

        -- Numerics
        threshold_value,

        -- Booleans
        is_successful,
        is_finished,

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at,

        -- Semi-structured data
        parse_json(output::varchar) as output

    from {{ source('deel_payroll_g2n_stream', 'comparison_run') }}
    where "_meta/op" != 'd'
)

select *
from final
