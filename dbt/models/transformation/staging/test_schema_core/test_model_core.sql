-- test_model_core.sql

{{ config(
    materialized = 'view',
    schema = 'test_model_core',
    tags = ['daily']
) }}

with final as (
    select 1 as test_column
)

select *
from final
