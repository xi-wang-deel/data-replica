-- stg_deel_ops_workbench__process_templates

    {{
      config(
        materialized = 'view',
        schema = 'deel_ops_workbench',
        tags = ['hourly']
      )
    }}

with final as (
    select
        -- IDs
        id as process_template_id,
        team_id as ops_team_id,
        created_by as created_ops_user_id,
        last_edited_by as last_edited_ops_user_id,

        -- strings
        name as process_template_name,
        lower(reference) as process_template_reference,
        internal_description as template_internal_description,
        external_description as template_external_description,

        -- timestamps
        created_at::timestamp_tz as process_template_created_at,
        updated_at::timestamp_tz as process_template_updated_at,
        flow_published_at::timestamp_tz as fivetran_synced_at
        -- Semi-structured data
    from {{ source('deel_ops_workbench_stream', 'process_templates') }}
    where "_meta/op" != 'd'
)

select *
from final
