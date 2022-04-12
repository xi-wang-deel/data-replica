{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "treasury",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

select 
    tftt.financial_transaction_tag_id,
    tftt.financial_transaction_id,
    tt.name as tag_name,
    tt.comment as tag_comment
from {{ active_snapshot('treasury_financial_transaction_tags_snapshot') }} tftt
    join {{ active_snapshot('treasury_tags_snapshot') }} tt
        on tt.tag_id = tftt.tag_id