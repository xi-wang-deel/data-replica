{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "transform"]
)}}

with base as (
    select
        custom_data_reports_id,
        source_report_id,
        profile_id as client_profile_id,
        cell_names_to_include, -- Flatten function not exists
        name as report_name,
        created_at,
        updated_at,
        deleted_at
    from {{ active_snapshot('custom_data_reports_snapshot') }}
)

select
    b.custom_data_reports_id,
    b.source_report_id,
    b.client_profile_id,
    b.report_name,
    b.created_at,
    b.updated_at,
    b.deleted_at,
    xo.value as column_type
from base as b,
    lateral flatten(b.cell_names_to_include) as xo
