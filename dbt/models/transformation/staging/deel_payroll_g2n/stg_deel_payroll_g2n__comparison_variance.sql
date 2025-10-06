-- stg_deel_payroll_g2n__comparison_variance.sql

{{ config(
    materialized = 'view',
    schema = 'deel_payroll_g2n',
    unique_key = 'comparison_variance_id',
    tags = ['hourly']
) }}


with final as (
    select

        -- IDs
        id as comparison_variance_id,
        comparison_run_id,
        comparison_rule_id,
        matcher_key,

        -- Strings
        status as variance_status,

        -- Numerics
        source_value,
        target_value,
        difference_absolute,
        difference_percentual,

        -- Booleans

        -- Timestamps
        created_at::timestamp_tz as created_at,
        updated_at::timestamp_tz as updated_at

        -- Semi-structured data

    from {{ source('deel_payroll_g2n_stream', 'comparison_variance') }}
    where "_meta/op" != 'd'
)

select *
from final
