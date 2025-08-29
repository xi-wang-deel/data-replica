-- stg_google_sheets_deel__deel_employee_subteam_mapping.sql

{{
  config(
    materialized = 'table',
    schema = 'google_sheets_deel',
    tags = ['hourly']
  )
}}

{% set default_department_subteam =
    {
     'Customer Support & Services': 'CX General',
     'Immigration & Mobility': 'GIX Non-US',
     'HR Experience': 'HRX General',
     'Global Service Center': 'GSC General'
    }
%}

with final as (
    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['deel_work_email', 'ops_department', 'sub_team', 'effective_from']) }} as unique_key,

        -- IDs

        -- Strings
        deel_work_email,
        ops_department,
        sub_team as subteam,

        -- Numerics

        -- Booleans

        -- Dates
        coalesce(effective_from, '1970-01-01') as effective_from, -- if no activated timestamp given, default to earliest possible date
        coalesce(effective_to, '9099-12-31') as effective_to

        -- Timestamps

        -- Semi-structured data

        -- Other
    --         row_number() over (partition by granular_process_id order by effective_from, effective_to) as process_changelog_order

    from {{ source('google_sheets_inhouse_ingestion', 'deel_employee_subteam_mapping') }}
)

select *
from final
