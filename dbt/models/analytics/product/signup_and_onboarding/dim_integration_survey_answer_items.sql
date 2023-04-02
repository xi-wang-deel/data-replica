{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "product",
    tags = ["hourly", "product"]
) }}

select
    answer_item_id,
    answer_id,
    category_value,
    selected_option_value,
    selected_option_free_text,
    created_at
from {{ active_snapshot('integration_survey_answer_items_snapshot') }}