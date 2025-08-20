-- int_floqast_reconciliations

{{
  config(
    materialized = 'table',
    schema = 'fintech',
    unique_key = 'floqast_reconciliation_id',
    tags = ['hourly']
  )
}}


with reconciliations as (
    select *
    from {{ ref('stg_api__floqast_reconciliations') }}
),

parse_json as (
    select
        *,
        try_parse_json(currency) as currency_json,
        currency_json['code']::string as currency_code,
        try_parse_json(period) as period_json,
        initcap(period_json['month']::string) as period_month,
        period_json['year']::string as period_year,
        to_date(concat(period_month, ' ', period_year), 'Mon YYYY') as period_date,
        try_parse_json(folder) as folder_json,
        folder_json['id']::string as folder_id,
        folder_json['name']::string as folder_name,
        try_parse_json(gl) as gl_json,
        try_parse_json(signatures) as signatures_json,
        try_parse_json(entity) as entity_json,
        entity_json['name']::string as entity_name,
        entity_json['workflow']['name']::string as workflow_name

    from reconciliations
),

reconciliations_with_signatures as (
    select
        r.floqast_reconciliation_id,
        boolor_agg(iff(s.assigned_group = 'reviewer', true, false)) as has_reviewer_assigned,
        boolor_agg(iff(s.assigned_group = 'preparer', true, false)) as has_preparer_assigned,
        boolor_agg(iff(s.assigned_group = 'reviewer' and s.signed_date is not null, true, false)) as has_reviewer_signature,
        boolor_agg(iff(s.assigned_group = 'preparer' and s.signed_date is not null, true, false)) as has_preparer_signature

    from reconciliations as r
        left join {{ ref('int_floqast_signatures') }} as s
            on r.floqast_reconciliation_id = s.floqast_reconciliation_id
    group by all
),

joined as (
    select
        r.*,
        s.has_reviewer_assigned,
        s.has_preparer_assigned,
        s.has_reviewer_signature,
        s.has_preparer_signature

    from parse_json as r
        left join reconciliations_with_signatures as s
            on r.floqast_reconciliation_id = s.floqast_reconciliation_id
),

final as (
    select
        -- IDs
        floqast_reconciliation_id,
        template_id,
        folder_id,

        -- Strings
        name,
        currency_code,
        tags,
        accounts,
        type,
        folder_name,
        entity_name,
        workflow_name,
        journalsource as journal_source,
        _audit_created_by,
        case
            when has_preparer_signature = false and has_reviewer_signature = false then '01. Preparer Not Signed | Reviewer Not Signed'
            when has_preparer_signature = true and has_reviewer_signature = false then '02. Preparer Signed | Reviewer Not Signed'
            when has_preparer_signature = true and has_reviewer_signature = true then '03. Preparer Signed | Reviewer Signed'
            when has_preparer_signature = false and has_reviewer_signature = true then '04. Preparer Not Signed | Reviewer Signed'
        end as signature_status,

        -- Numerics
        glbalance as gl_balance,

        -- Booleans
        has_reviewer_assigned,
        has_preparer_assigned,
        has_reviewer_signature,
        has_preparer_signature,
        iff(has_reviewer_signature = true and has_preparer_signature = true, true, false) as has_both_signature,

        -- Dates
        period_date,

        -- Timestamps
        updated_at,
        _audit_created_date,

        -- Semi-structured data
        currency_json,
        period_json,
        folder_json,
        gl_json,
        signatures_json,
        entity_json

        -- Other

    from joined
)

select *
from final
