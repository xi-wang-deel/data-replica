-- int_floqast_checklists

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'floqast_checklist_id',
    tags = ['hourly']
  )
}}


with checklist as (
    select *
    from {{ ref('stg_api__floqast_checklists') }}
),

parse_json as (
    select
        *,
        parse_json(period) as period_json,
        initcap(period_json['month']::string) as period_month,
        period_json['year']::string as period_year,
        to_date(concat(period_month, ' ', period_year), 'Mon YYYY') as period_date,
        parse_json(folder) as folder_json,
        folder_json['id']::string as folder_id,
        folder_json['name']::string as folder_name,
        try_parse_json(signatures) as signatures_json

    from checklist
),

entities as (
    select distinct
        entity_json['_id']::string as entity_id,
        entity_name,
        workflow_name

    from {{ ref('int_floqast_reconciliations') }}
),

checklist_with_signatures as (
    select
        c.floqast_checklist_id,
        boolor_agg(iff(s.assigned_group = 'reviewer', true, false)) as has_reviewer_assigned,
        boolor_agg(iff(s.assigned_group = 'preparer', true, false)) as has_preparer_assigned,
        boolor_agg(iff(s.assigned_group = 'reviewer' and s.signed_date is not null, true, false)) as has_reviewer_signature,
        boolor_agg(iff(s.assigned_group = 'preparer' and s.signed_date is not null, true, false)) as has_preparer_signature

    from checklist as c
        left join {{ ref ('int_floqast_signatures') }} as s
            on c.floqast_checklist_id = s.floqast_checklist_id
    group by all
),

joined as (
    select
        c.*,
        coalesce(e.entity_name, 'unknown_entity_name') as entity_name,
        coalesce(e.workflow_name, 'unknown_workflow_name') as workflow_name,
        s.has_reviewer_assigned,
        s.has_preparer_assigned,
        s.has_reviewer_signature,
        s.has_preparer_signature

    from parse_json as c
        left join entities as e on c.entity_id = e.entity_id
        left join checklist_with_signatures as s
            on c.floqast_checklist_id = s.floqast_checklist_id
),

final as (
    select
        -- Primary Key
        floqast_checklist_id,

        -- IDs
        entity_id,
        template_id,
        folder_id,

        -- Strings
        description,
        _audit_created_by,
        tags,
        folder_name,
        entity_name,
        workflow_name,
        case
            when has_preparer_signature = false and has_reviewer_signature = false then '01. Preparer Not Signed | Reviewer Not Signed'
            when has_preparer_signature = true and has_reviewer_signature = false then '02. Preparer Signed | Reviewer Not Signed'
            when has_preparer_signature = true and has_reviewer_signature = true then '03. Preparer Signed | Reviewer Signed'
            when has_preparer_signature = false and has_reviewer_signature = true then '04. Preparer Not Signed | Reviewer Signed'
        end as signature_status,

        -- Numerics

        -- Booleans
        has_reviewer_assigned,
        has_preparer_assigned,
        has_reviewer_signature,
        has_preparer_signature,
        iff(has_reviewer_signature = true and has_preparer_signature = true, true, false) as has_both_signature,

        -- Dates
        period_date,

        -- Timestamps
        _audit_created_date,

        -- Semi-structured data
        period_json,
        folder_json,
        signatures_json

        -- Other

    from joined
)

select *
from final
