-- stg_machine_learning_deel__client_scoring_predictions.sql

{{
  config(
    materialized = 'view',
    schema = 'machine_learning_deel',
    tags = ['temp_monthly']
  )
}}

with final as (
    select
        organization_id || '-' || analysed_month as id,
        organization_id,
        analysed_month as month,
        prediction,
        round(probability, 4) as probability,
        saved_at
    from {{ source('machine_learning_deel', 'client_scoring_predictions') }}
)

select *
from final
