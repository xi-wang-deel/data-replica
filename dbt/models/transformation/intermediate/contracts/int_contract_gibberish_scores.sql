-- int_contract_gibberish_scores.sql

{{
  config(
    materialized = 'table',
    schema = 'contracts',
    tags = ['hourly']
  )
}}

with final as (

    select * -- Select * instead of explicitly selecting all columns, in case columns are added to the ML component of the project.
    from {{ source('machine_learning_transformation_deel', 'contract_gibberish_scores') }}
    -- Make contracts that have not been manually reviewed appear first, sorted by probability of gibberish name
    order by is_manually_reviewed_fake_contract asc, gibberish_score_name desc

)

select *
from final
