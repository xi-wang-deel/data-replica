-- legalpad_customer_acquisition_costs.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'marketing_legalpad',
    unique_key = 'cac_surrogate_key',
    enabled = false,
    tags = ['legalpad'],
  )
}}

with int_cac_model as (
    select
        cac_surrogate_key,
        month,
        channel_category,
        num_leads_created,
        cost_per_lead,
        num_opps_created,
        cost_per_opp,
        num_deals_booked,
        cost_per_deal
    from
        {{ ref("int_legalpad_customer_acquisition_cost") }}
)

select *
from int_cac_model
