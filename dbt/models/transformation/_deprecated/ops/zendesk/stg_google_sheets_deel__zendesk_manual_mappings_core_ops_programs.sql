-- stg_google_sheets_deel__zendesk_manual_mappings_core_ops_programs.sql

{{ config(
    materialized = 'view',
    schema = 'google_sheets_deel',
    tags = ['zendesk_support'],
    enabled = false
  )
}}

with final as (
    select
        concat('''', ops_program, '''') as core_ops_program,
        root_cause_1,
        logic_root_cause_1,
        replace(ltrim(
            coalesce(coalesce(concat('custom_root_cause_support ', logic_root_cause_1, root_cause_1), null), ''),
            'and '
        ), ')and', ') and') as sql_key

    from
        {{ source('google_sheet_inhouse_ingestion', 'data_zendesk_manual_mappings_repository_core_ops_programs') }}
)

select * from final
