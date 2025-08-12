-- int_floqast_signatures

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'signature_id',
    tags = ['hourly']
  )
}}

with checklists as (
    select
        floqast_checklist_id,
        null as floqast_reconciliation_id,
        'checklists' as source,
        try_parse_json(signatures) as signatures_json

    from {{ ref('stg_api__floqast_checklists') }}
    where signatures != '[]'
),

reconciliations as (
    select
        null as floqast_checklist_id,
        floqast_reconciliation_id,
        'reconciliations' as source,
        try_parse_json(signatures) as signatures_json

    from {{ ref('stg_api__floqast_reconciliations') }}
    where signatures != '[]'
),

unioned as (
    select
        *
    from checklists
    union all
    select
        *
    from reconciliations
),

flatten_json as (
    select
        floqast_checklist_id,
        floqast_reconciliation_id,
        source,
        f.index as signature_idx,
        f.value as json

    from unioned,
    lateral flatten(input => signatures_json) f
),

cleaned_json as (
    select
        floqast_checklist_id,
        floqast_reconciliation_id,
        source,
        signature_idx,
        json['assignedTo']::string as assigned_to,
        json['assignedToUser']::string as assigned_to_user,
        json['dueDate']::string as due_date,
        json['group']::string as assigned_group,
        json['id']::string as id,
        json['metaData']::string as meta_data,
        json['signedBy']::string as signed_by,
        json['signedDate']::string as signed_date,
        json

    from flatten_json
),

final as (
    select
        -- Primary Key
        {{ dbt_utils.generate_surrogate_key(['floqast_checklist_id', 'floqast_reconciliation_id', 'signature_idx', 'source']) }} as signature_id,

        -- IDs
        floqast_checklist_id,
        floqast_reconciliation_id,
        assigned_to,
        signed_by,

        -- Strings
        source,
        assigned_group,

        -- Numerics

        -- Booleans

        -- Dates
        due_date,
        signed_date,

        -- Timestamps

        -- Semi-structured data
        assigned_to_user,
        meta_data,
        json

        -- Other

    from cleaned_json
)
select *
from final