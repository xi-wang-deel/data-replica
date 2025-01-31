-- looker_dim_invoices

-- this model is being created to replicate the old fact_invoices and use it in looker
-- we will be using this to allow us to deprecate base and fact invoices
-- and then we will work in refactoring looker dashboards to either use child or parent invoices

-- THIS MODEL IS NOT TO BE USED TO BUILD ANY NEW CONTENT, EITHER IN DBT OR IN LOOKER
-- once the looker refactor has been compelted this model will be deprecated

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core',
    tags = ['hourly']
) }}

with unioned as (
    {{ dbt_utils.union_relations([
        ref('dim_child_invoices'),
        ref('dim_credit_notes'),
        ref('dim_payment_statements'),
        ref('dim_refund_statements')
    ])}}
)

select *
from unioned
-- excluding dupe that seems wrong as it meets criteria for both ps and cn
-- waiting for engineering to fix it
where invoice_id != '3552349'