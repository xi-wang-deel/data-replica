-- stg_data_science_deel__data_science_test_enriched.sql

{{ config(
    materialized = 'view',
    schema = 'data_science_deel'
) }}

with final as (
    select
        test_column,
        test_enriched_column
    from {{ source('data_science', 'data_science_test_enriched') }}
)

select *
from final
