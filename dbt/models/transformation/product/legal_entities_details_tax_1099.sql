{{ config(
    materialized = "table",
    schema = "product",
    tags = ["hourly", "product"]
) }}

with le_status as (
    select
        s.legal_entity_id,
        s.year,
        case
            when max(s.is_failed) > 0 then 'Failed'
            when ( array_contains( 'PDF_GENERATED'::variant, array_agg(distinct s.tax_form_status))) then 'Waiting for Client Submission'
            when (array_size(array_agg(distinct s.tax_form_status)) = 1 and array_contains( 'SUBMITTED'::variant, array_agg(distinct s.tax_form_status))) then 'Submitted'
            when ( array_contains( 'SUBMITTED'::variant, array_agg(distinct s.tax_form_status))) then 'Submitted Partially'
        else
            'Waiting for Client Submission / Invalid LE Details / Invalid W9'
        end as le_overall_status,
        array_agg(distinct s.tax_form_status) as array_all_statuses,
        count(*) as total_forms,
        count(distinct s.contractor_profile_id) as total_us_contractors,
        max (s.t1099_submitted_at) overall_submission_at
    from
        {{ ref('legal_entities_tax_1099_forms') }} as s
    group by
        s.legal_entity_id,
        s.year
)

select distinct
    l.legal_entity_id,
    le.name as legal_entity_name,
    o.organization_id,
    o.name as organization_name,
    p.name as client_name,
    coalesce(le.email, p.email, p.company_data['personal']['email']) as client_email,
    l.year as tax_year,
    l.le_overall_status,
    l.array_all_statuses,
    l.total_forms,
    l.total_us_contractors,
    l.overall_submission_at
from
     le_status as l
left join {{ ref('legal_entities_snapshot') }} as le
        on l.legal_entity_id = le.legal_entity_id
        and  le.dbt_valid_to is null
left join {{ ref('organizations_snapshot') }} as o
        on o.organization_id = le.organization_id
        and  o.dbt_valid_to is null
--left join {{ ref('organization_profile_snapshot') }} as op
  --on op.organization_id = o.organization_id
left join {{ ref('profile_snapshot') }} as p
        on le.creator_profile_id = p.profile_id
        and  p.dbt_valid_to is null
--where p.profile_type = 'client'




