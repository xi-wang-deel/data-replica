-- test_model_contracts.sql

{{ config(
    materialized = 'view',
    schema = 'test_model_contracts',
    tags = ['daily']
) }}

with final as (
    select 1 as test_column
)

select *
from final
