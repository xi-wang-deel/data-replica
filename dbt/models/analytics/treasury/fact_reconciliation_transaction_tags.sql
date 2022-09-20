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
from {{ active_snapshot('treasury_reconciliation_transaction_tags_snapshot') }} tftt
    join {{ active_snapshot('treasury_tags_snapshot') }} tt
        on tt.tag_id = tftt.tag_id