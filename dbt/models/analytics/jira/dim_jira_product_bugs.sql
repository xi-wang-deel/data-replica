{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "jira",
    tags = ["jira"]
) }}


select *
    from {{ ref('jira_product_bugs') }}
