{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "treasury",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

select
    tftt.reconciliation_transaction_tag_id,
    tftt.reconciliation_id,
    tt.name as tag_name,
    tt.comment as tag_comment
from {{ ref('stg_deel_treasury__reconciliation_transaction_tags') }} tftt
    join {{ ref('stg_deel_treasury__tags') }} tt
        on tt.tag_id = tftt.tag_id