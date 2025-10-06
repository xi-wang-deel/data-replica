-- stg_google_sheets_deel__ops_p4p_performance_kpis.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['daily']
) }}

with kpis as (
    select * from {{ source('google_sheets_inhouse_ingestion', 'ops_performance_kpis') }}
),

final as (
    select
        -- IDs
        kpi_id as kpi_id,
        {{ dbt_utils.generate_surrogate_key(['_row']) }} as score_id,
        -- Strings
        team as team,
        subteam as subteam,
        kpi_assignment_type as kpi_assignment_type,
        kpi_assignment_id as kpi_assignment_id,
        kpi_assignment_exclude_id as kpi_assignment_exclude_email,
        kpi_source as kpi_source,
        kpi_type as kpi_type,
        kpi_name as kpi_name,
        kpi_category as kpi_category,
        kpi_unit_type as kpi_unit_type,
        description as description,
        strategy as strategy,
        -- Numbers
        regexp_replace(weight, '%', '') / 100.0 as scoring_weight,
        threshold_type as threshold_type,
        try_cast(low as float) as low_threshold,
        try_cast(high as float) as high_threshold,
        -- Dates
        to_date(valid_from, 'MON-YY') as valid_from,
        to_date(valid_to, 'MON-YY') as valid_to
    from kpis
)

select * from final
