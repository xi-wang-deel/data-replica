-- int_workbench_deel__gsc_workbench_schedule_source_types.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['daily']
) }}

with base_schedules as (
    select *
    from {{ ref('base_workbench_deel__ops_gsc_workbench_schedules') }}
),

schedule_source_types_flattened as (
    select
        bs.gsc_workbench_schedule_id,
        bs.schedule_name,
        source_config.value['Workbench Source Type']::string as workbench_source_type,
        coalesce(
            try_to_date(source_config.value['Valid From']::string, 'MM/DD/YYYY'),
            '1900-01-01'::date
        ) as source_type_valid_from,
        coalesce(
            try_to_date(source_config.value['Valid To']::string, 'MM/DD/YYYY'),
            '9999-12-31'::date
        ) as source_type_valid_to
        
    from base_schedules as bs
        cross join lateral flatten(input => bs.all_source_types_raw) as schedule_config
        cross join lateral flatten(input => schedule_config.value['Source Types']) as source_config
    where schedule_config.value['Schedule Name']::string = bs.schedule_name
),

final as (
    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['gsc_workbench_schedule_id', 'workbench_source_type', 'source_type_valid_from']) }} as schedule_source_type_key,

        -- IDs
        gsc_workbench_schedule_id,

        -- Strings
        schedule_name,
        workbench_source_type,

        -- Numerics

        -- Booleans

        -- Dates
        source_type_valid_from,
        source_type_valid_to

        -- Timestamps

        -- Semi-structured data

        -- Other    

    from schedule_source_types_flattened
)

select *
from final
