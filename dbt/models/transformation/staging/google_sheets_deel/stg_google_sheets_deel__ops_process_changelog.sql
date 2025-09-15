-- stg_google_sheets_deel__ops_process_changelog

{{
  config(
    materialized = 'table',
    schema = 'google_sheets_deel',
    tags = ['hourly']
  )
}}

with final as (
    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['process_id::number', 'sub_process_id', 'activated_at']) }} as unique_key,

        -- IDs
        process_id::number as process_id,
        parent_process_id::number as parent_process_id,
        sub_process_id,
        iff(granularity = 'sub_process', sub_process_id, process_id) as granular_process_id,

        -- Strings
        team,
        owner as owner_name,
        platform as tool,
        process_name,
        sub_process_name,
        lower(
            regexp_replace(
                regexp_replace(
                    replace(
                        regexp_replace(process_name, '[^a-zA-Z0-9 ]', ''),
                        ' ', '_'
                    ),
                    '_+', '_'
                ),
                '^_+|_+$', ''
            )
        ) as process_key,
        lower(
            regexp_replace(
                regexp_replace(
                    replace(
                        regexp_replace(sub_process_name, '[^a-zA-Z0-9 ]', ''),
                        ' ', '_'
                    ),
                    '_+', '_'
                ),
                '^_+|_+$', ''
            )
        ) as sub_process_key,
        iff(granularity = 'sub_process', sub_process_key, process_key) as process_join_key,
        operational_unit,
        workbench_team,
        workbench_task_filter,
        comparison_type as workbench_comparison_type,
        jira_tpt_sla,
        jira_trt_sla,
        sla_name,
        granularity,
        iff(
            sla_value_target is null, null,
            team || ' - ' || process_name || ' - TPT ' || coalesce(sla_name, '')
        ) as formatted_sla_name,
        main_sla_metric,

        -- Numerics
        sla_value_target,
        sla_value_unit,
        iff(
            sla_value_target is not null,
            coalesce(nullif(sla_in_business_hours, '')::boolean, true),
            null
        ) as is_sla_in_business_hours,
        case
            when sla_value_unit = 'seconds' then sla_value_target
            when sla_value_unit = 'minutes' then sla_value_target * 60
            when sla_value_unit = 'hours' then sla_value_target * 3600
            when sla_value_unit = 'days' then sla_value_target * 86400
        end as sla_target_seconds,

        -- Booleans
        iff(tool = 'workbench', coalesce(assignee_required::boolean, false), assignee_required::boolean) as is_workbench_assignee_required,

        -- Dates
        coalesce(nullif(activated_at, ''), '1970-01-01')::timestamp as effective_from, -- if no activated timestamp given, default to earliest possible date
        coalesce(nullif(deactivated_at, ''), '9099-12-31')::timestamp as effective_to,

        -- Timestamps
        inserted_at::timestamp_tz as row_inserted_at,

        -- Semi-structured data

        -- Other
        row_number() over (partition by granular_process_id order by effective_from, effective_to) as process_changelog_order

    from {{ source('google_sheets_inhouse_ingestion', 'ops_process_changelog') }}
)

select *
from final
