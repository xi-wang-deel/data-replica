-- dim_custom_data_reports.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    tags = ['postgres_rds_dimensions', 'hourly', 'transform']
) }}

with generic_report_types as (
    select distinct report_id as non_integer_report_ids
    from {{ ref('stg_deel_public__profile_favorite_data_reports') }}
    where try_cast(report_id as integer) is null
),

filtered_public_favorite_data_reports as (
    select
        *,
        report_id::text as report_id_text
    from {{ ref('stg_deel_public__profile_favorite_data_reports') }} as favorite_data_reports
    where favorite_data_reports.report_id not in (select non_integer_report_ids from generic_report_types)
),

base as (
    select
        custom_data_reports_id,
        source_report_id,
        profile_id as client_profile_id,
        cell_names_to_include,
        name as report_name,
        created_at,
        updated_at,
        deleted_at
    from {{ ref('stg_deel_public__custom_data_reports') }}
),

cross_join as (
    select
        base.custom_data_reports_id::text as custom_data_reports_id,
        base.source_report_id,
        base.client_profile_id,
        base.report_name,
        base.created_at,
        base.updated_at,
        base.deleted_at,
        xo.value::string as column_type
    from base,
        lateral flatten(cell_names_to_include) as xo
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['cross_join.custom_data_reports_id', 'cross_join.column_type']) }} as dim_custom_data_reports_id,
        cross_join.*,
        iff(favorite_data_reports.report_id is not null, true, false) as is_favorite
    from cross_join
    left join filtered_public_favorite_data_reports as favorite_data_reports
        on favorite_data_reports.report_id_text = cross_join.custom_data_reports_id
)

select *
from final
