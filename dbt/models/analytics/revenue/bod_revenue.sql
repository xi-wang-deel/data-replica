{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["fact_revenues", "revenue"]
) }}

select
       bd.month,
       bd.payments,
       bd.fx,
       bd.saas_contractor,
       bd.saas_eor,
       bd.card,
       bd.advance,
       bd.zeitgold,
       bd.total
from {{ ref('bod_q321_revenues') }} bd